using System.ComponentModel.DataAnnotations;
using System.Security.Claims;
using LocalPro.Web.Data;
using LocalPro.Web.Domain;
using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;
namespace LocalPro.Web.Services;
public static class MobileAdmin {
 public static void MapMobileAdmin(this WebApplication app){
 var admin=app.MapGroup("/api/admin").RequireAuthorization(p=>p.AddAuthenticationSchemes(IdentityConstants.BearerScheme).RequireRole("Admin"));
 admin.MapGet("/overview",async(AppDbContext db)=>new{requests=await db.ServiceRequests.CountAsync(),waiting=await db.ServiceRequests.CountAsync(r=>r.Status==ServiceRequestStatus.Received),professionals=await db.Professionals.CountAsync(p=>p.Approved),users=await db.Users.CountAsync()});
 admin.MapGet("/services",async(AppDbContext db)=>await db.Categories.AsNoTracking().OrderBy(c=>c.SortOrder).ToListAsync());
 admin.MapPost("/services",async(Category input,AppDbContext db,ClaimsPrincipal u)=>{if(string.IsNullOrWhiteSpace(input.Name)||input.Name.Length>80||string.IsNullOrWhiteSpace(input.Icon)||input.Icon.Length>20||input.Group.Length>30||input.Description.Length>300||input.VisitFee<0||input.VisitFee>10000000)return Results.BadRequest(new{error="Check service fields."});if(await db.Categories.AnyAsync(c=>c.Id!=input.Id&&c.Name==input.Name.Trim()))return Results.BadRequest(new{error="Service name already exists."});var c=input.Id==0?new Category():await db.Categories.FindAsync(input.Id);if(c==null)return Results.NotFound();if(input.Id==0)db.Add(c);c.Name=input.Name.Trim();c.Icon=input.Icon;c.Group=input.Group;c.Description=input.Description;c.Active=input.Active;c.VisitFee=input.VisitFee;c.SortOrder=input.SortOrder;db.AuditEvents.Add(new(){ActorId=u.FindFirstValue(ClaimTypes.NameIdentifier)!,Action="Saved service from mobile: "+c.Name});await db.SaveChangesAsync();return Results.Ok();});
 admin.MapGet("/users",async(AppDbContext db)=>await db.Users.AsNoTracking().OrderBy(u=>u.DisplayName).Take(200).Select(u=>new{u.Id,u.DisplayName,u.Email}).ToListAsync());
 admin.MapGet("/invoices",async(PaymentService payments)=>(await payments.Query.AsNoTracking().OrderByDescending(i=>i.CreatedUtc).Take(200).ToListAsync()).Select(PaymentService.Dto));
 admin.MapPost("/invoices",async(MobileInvoice input,PaymentService payments,ClaimsPrincipal u)=>{await payments.Create(u,input.RequestId,input.Total,input.Notes);return Results.Ok();});
 admin.MapPost("/payments",async(MobilePayment input,PaymentService payments,ClaimsPrincipal u)=>{await payments.Record(u,input.InvoiceId,input.Amount,input.Method,input.Reference,input.Key);return Results.Ok();});
 admin.MapGet("/settings",async(ConfigurationService config)=>ConfigurationService.Public(await config.Get()));
 admin.MapPost("/settings",async(MobileBrand input,AppDbContext db,ConfigurationService config,ClaimsPrincipal u)=>{if(string.IsNullOrWhiteSpace(input.Name)||input.Name.Length>80||input.Tagline.Length>160||string.IsNullOrWhiteSpace(input.City)||input.City.Length>80||!System.Text.RegularExpressions.Regex.IsMatch(input.PrimaryColor,"^#[0-9a-fA-F]{6}$")||!System.Text.RegularExpressions.Regex.IsMatch(input.AccentColor,"^#[0-9a-fA-F]{6}$"))return Results.BadRequest(new{error="Check name, location and hex colors."});var s=await db.SiteSettings.SingleAsync(s=>s.Id==1);s.AppName=input.Name.Trim();s.Tagline=input.Tagline.Trim();s.City=input.City.Trim();s.PrimaryColor=input.PrimaryColor;s.AccentColor=input.AccentColor;s.RegistrationEnabled=input.RegistrationEnabled;s.ProductsEnabled=input.ProductsEnabled;s.UpdatedUtc=DateTime.UtcNow;db.AuditEvents.Add(new(){ActorId=u.FindFirstValue(ClaimTypes.NameIdentifier)!,Action="Updated branding from mobile"});await db.SaveChangesAsync();return Results.Ok();});
 }
}
public record MobileInvoice(int RequestId,decimal Total,string? Notes);
public record MobilePayment(int InvoiceId,decimal Amount,string Method,string? Reference,string Key);
public record MobileBrand(string Name,string Tagline,string City,string PrimaryColor,string AccentColor,bool RegistrationEnabled,bool ProductsEnabled);
