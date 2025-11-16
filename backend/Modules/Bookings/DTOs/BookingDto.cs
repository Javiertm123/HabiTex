// --- NAMESPACE CORREGIDO (Sin .API) ---
namespace HabiTechs.Modules.Bookings.DTOs;

public class BookingDto
{
    public Guid Id { get; set; }
    public string AmenityName { get; set; }
    public DateOnly BookingDate { get; set; }
    public string Status { get; set; }
    public string ResidentEmail { get; set; }
    public DateTime CreatedAt { get; set; }
}