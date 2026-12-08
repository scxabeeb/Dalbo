using System.Security.Claims;
using LocalPro.Web.Data;
using LocalPro.Web.Domain;
using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;
namespace LocalPro.Web.Services;
public static class AccountDeletion {
 public static void MapAccountDeletion(this WebApplication app){
 app.MapPost("/api/account/delete",async(DeleteAccountInput input,ClaimsPrincipal principal,UserManager<AppUser> users,AppDbContext db,IWebHostEnvironment env)=>{
 var id=principal.FindFirstValue(ClaimTypes.NameIdentifier)!;var user=await users.FindByIdAsync(id);if(user==null)return Results.Unauthorized();
 if(input.Confirmation!="DELETE")return Results.BadRequest(new{error="Type DELETE to confirm permanent account deletion."});
 if(await users.HasPasswordAsync(user)&&!await users.CheckPasswordAsync(user,input.Password??""))return Results.BadRequest(new{error="Enter your current password to delete your account."});
 if(await users.IsInRoleAsync(user,"Admin")&&(await users.GetUsersInRoleAsync("Admin")).Count<2)return Results.BadRequest(new{error="Assign another administrator before deleting the last administrator account."});
 await using var tx=await db.Database.BeginTransactionAsync();
 var requests=await db.ServiceRequests.Where(r=>r.CustomerId==id).ToListAsync();var photos=requests.Where(r=>r.PhotoFile!=null).Select(r=>r.PhotoFile!).ToList();
 foreach(var r in requests){r.Description="Deleted account request";r.Address="";r.City="";r.PhotoFile=null;r.PhotoType=null;if(r.Status!=ServiceRequestStatus.Completed&&r.Status!=ServiceRequestStatus.Cancelled){r.Status=ServiceRequestStatus.Cancelled;db.ServiceRequestEvents.Add(new(){ServiceRequestId=r.Id,Status=r.Status,ActorId=id});}r.UpdatedUtc=DateTime.UtcNow;}
 var profiles=await db.Professionals.Where(p=>p.UserId==id).ToListAsync();foreach(var p in profiles){p.Name="Deleted professional";p.Bio="";p.Phone="";p.City="";p.Neighborhood="";p.Approved=false;p.AcceptingRequests=false;}
 await db.Messages.Where(m=>m.SenderId==id).ExecuteUpdateAsync(s=>s.SetProperty(m=>m.Text,"Message removed by account deletion"));
 await db.Appointments.Where(a=>a.CustomerId==id).ExecuteUpdateAsync(s=>s.SetProperty(a=>a.Address,"").SetProperty(a=>a.Description,"Deleted account appointment"));
 await db.Reviews.Where(r=>r.Appointment.CustomerId==id).ExecuteUpdateAsync(s=>s.SetProperty(r=>r.Text,""));
 await db.Notifications.Where(n=>n.UserId==id).ExecuteDeleteAsync();await db.Favorites.Where(f=>f.UserId==id).ExecuteDeleteAsync();await db.Blocks.Where(b=>b.UserId==id||b.BlockedUserId==id).ExecuteDeleteAsync();
 foreach(var login in await users.GetLoginsAsync(user))await users.RemoveLoginAsync(user,login.LoginProvider,login.ProviderKey);
 var roles=await users.GetRolesAsync(user);if(roles.Count>0)await users.RemoveFromRolesAsync(user,roles);
 user.DisplayName="Deleted account";user.UserName="deleted-"+Guid.NewGuid().ToString("N");user.Email="deleted-"+Guid.NewGuid().ToString("N")+"@account.invalid";user.NormalizedEmail=null;user.PhoneNumber=null;user.PasswordHash=null;user.EmailConfirmed=false;user.PhoneNumberConfirmed=false;user.TwoFactorEnabled=false;user.LockoutEnabled=true;user.LockoutEnd=DateTimeOffset.MaxValue;
 var result=await users.UpdateAsync(user);if(!result.Succeeded)throw new RuleException("Unable to delete account. Please contact support.");await users.UpdateSecurityStampAsync(user);
 await db.UserTokens.Where(t=>t.UserId==id).ExecuteDeleteAsync();
 db.AuditEvents.Add(new(){ActorId=id,Action="Account deleted and personal profile data removed"});await db.SaveChangesAsync();await tx.CommitAsync();
 foreach(var photo in photos){if(Path.GetFileName(photo)!=photo)continue;var path=Path.Combine(env.ContentRootPath,"App_Data","request-photos",photo);try{File.Delete(path);}catch(IOException){}}
 return Results.Ok();
 }).RequireAuthorization(p=>p.AddAuthenticationSchemes(IdentityConstants.BearerScheme).RequireAuthenticatedUser()).RequireRateLimiting("auth");
 }
}
public record DeleteAccountInput(string Confirmation,string? Password);
