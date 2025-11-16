using System.ComponentModel.DataAnnotations;

// --- NAMESPACE CORREGIDO (Sin .API) ---
namespace HabiTechs.Modules.Bookings.DTOs;

public class CreateBookingDto
{
    [Required]
    public string AmenityName { get; set; } 

    [Required]
    public DateOnly BookingDate { get; set; }
}