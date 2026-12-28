using LocalPro.Web.Domain;
using Microsoft.AspNetCore.Identity;
using Microsoft.Extensions.Options;

namespace LocalPro.Web.Services;

// Corrupt stored credentials must fail closed, rather than crash either login endpoint.
public sealed class ResilientPasswordHasher(
    IOptions<PasswordHasherOptions> options,
    ILogger<ResilientPasswordHasher> logger) : PasswordHasher<AppUser>(options)
{
    public override PasswordVerificationResult VerifyHashedPassword(
        AppUser user, string hashedPassword, string providedPassword)
    {
        try
        {
            return base.VerifyHashedPassword(user, hashedPassword, providedPassword);
        }
        catch (Exception exception) when (exception is FormatException or ArgumentException)
        {
            logger.LogWarning("Invalid stored password record for account {AccountId}; password recovery is required.", user.Id);
            return PasswordVerificationResult.Failed;
        }
    }
}
