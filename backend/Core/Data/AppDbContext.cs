// --- USINGS CORREGIDOS ---
using HabiTechs.Modules.Access.Models;
using HabiTechs.Modules.Community.Models;
using HabiTechs.Modules.Bookings.Models; 
using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.Identity.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore;
using HabiTechs.Modules.Finance.Models;
// --- NAMESPACE CORREGIDO ---
namespace HabiTechs.Core.Data;

public class AppDbContext : IdentityDbContext<IdentityUser>
{
    public AppDbContext(DbContextOptions<AppDbContext> options) : base(options)
    {
    }
    
    // Módulo de Acceso
    public DbSet<Visit> Visits { get; set; }
    public DbSet<Parcel> Parcels { get; set; }
    
    // Módulo de Comunidad
    public DbSet<Announcement> Announcements { get; set; }
    public DbSet<Ticket> Tickets { get; set; }
    
    // Módulo de Reservas
    public DbSet<Booking> Bookings { get; set; }
    public DbSet<Expense> Expenses { get; set; }
}