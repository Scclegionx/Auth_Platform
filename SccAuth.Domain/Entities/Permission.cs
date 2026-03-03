using SccAuth.Domain.Common;

namespace SccAuth.Domain.Entities;

public class Permission : BaseEntity
{
    public Guid PermissionId { get; set; }
    public required string Name { get; set; }
    public string? DisplayName { get; set; }
    public string? Description { get; set; }
    public required string Resource { get; set; }
    public required string Action { get; set; }
    public bool IsSystemPermission { get; set; } = false;

    // Navigation properties
    public ICollection<RolePermission> RolePermissions { get; set; } = new List<RolePermission>();
}

