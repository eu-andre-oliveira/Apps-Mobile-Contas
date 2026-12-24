using System.Security.Claims;
using ContasApi.Application.Abstractions;

namespace ContasApi.Api;

/// <summary>Identificador estável do usuário no Entra ID ("oid"); nunca vem do corpo da requisição.</summary>
public class CurrentUser(IHttpContextAccessor accessor) : ICurrentUser
{
    public string Id
    {
        get
        {
            var u = accessor.HttpContext?.User;
            return u?.FindFirstValue("http://schemas.microsoft.com/identity/claims/objectidentifier")
                   ?? u?.FindFirstValue("oid")
                   ?? throw new UnauthorizedAccessException("Token sem claim oid.");
        }
    }
}
