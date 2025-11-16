using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;
using Microsoft.AspNetCore.Identity;

namespace HabiTechs.Modules.Access.Models;

public class Parcel
{
    public Guid Id { get; set; } = Guid.NewGuid();

    [Required]
    public string ResidentId { get; set; }
    [ForeignKey("ResidentId")]
    public IdentityUser Resident { get; set; }
    
    public string Description { get; set; }
    public string ReceivedBy { get; set; } // Nombre del guardia
    public DateTime ReceivedAt { get; set; } = DateTime.UtcNow;
    public DateTime? NotifiedAt { get; set; }
    public DateTime? PickedUpAt { get; set; }
}