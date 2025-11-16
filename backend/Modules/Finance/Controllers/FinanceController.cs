using HabiTechs.Core.Data;
using HabiTechs.Modules.Finance.DTOs;
using HabiTechs.Modules.Finance.Models;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using System.Security.Claims;

// (Namespace 100% Corregido)
namespace HabiTechs.Modules.Finance.Controllers;

[ApiController]
[Route("api/[controller]")]
[Authorize]
public class FinanceController : ControllerBase
{
    private readonly AppDbContext _context;
    private readonly UserManager<IdentityUser> _userManager;

    public FinanceController(AppDbContext context, UserManager<IdentityUser> userManager)
    {
        _context = context;
        _userManager = userManager;
    }

    // GET: api/finance/my-debt (Para el Residente)
    [HttpGet("my-debt")]
    [Authorize(Roles = "Residente")]
    public async Task<ActionResult<IEnumerable<ExpenseDto>>> GetMyDebt()
    {
        var residentId = User.FindFirstValue(ClaimTypes.NameIdentifier);

        var debts = await _context.Expenses
            .Include(e => e.Resident)
            .Where(e => e.ResidentId == residentId && !e.IsPaid) // Solo deudas pendientes
            .OrderBy(e => e.DueDate)
            .Select(e => MapToDto(e))
            .ToListAsync();
        
        return Ok(debts);
    }
    
    // GET: api/finance/all (Para el Admin)
    [HttpGet("all")]
    [Authorize(Roles = "Admin")]
    public async Task<ActionResult<IEnumerable<ExpenseDto>>> GetAllExpenses()
    {
        var expenses = await _context.Expenses
            .Include(e => e.Resident)
            .OrderByDescending(e => e.CreatedAt)
            .Select(e => MapToDto(e))
            .ToListAsync();
        
        return Ok(expenses);
    }

    // POST: api/finance/charge (Para el Admin)
    [HttpPost("charge")]
    [Authorize(Roles = "Admin")]
    public async Task<ActionResult<ExpenseDto>> CreateExpense(CreateExpenseDto createDto)
    {
        var resident = await _userManager.FindByEmailAsync(createDto.ResidentEmail);
        if (resident == null)
        {
            return BadRequest(new { message = "Residente con ese email no encontrado." });
        }

        var newExpense = new Expense
        {
            ResidentId = resident.Id,
            Title = createDto.Title,
            Description = createDto.Description,
            Amount = createDto.Amount,
            DueDate = createDto.DueDate.ToDateTime(TimeOnly.MinValue), // Convertir DateOnly
            IsPaid = false,
            CreatedAt = DateTime.UtcNow
        };

        await _context.Expenses.AddAsync(newExpense);
        await _context.SaveChangesAsync();

        newExpense.Resident = resident; // Asignar para el MapToDto
        return CreatedAtAction(nameof(GetAllExpenses), new { id = newExpense.Id }, MapToDto(newExpense));
    }

    // PUT: api/finance/{id}/mark-as-paid (Para el Admin)
    [HttpPut("{id}/mark-as-paid")]
    [Authorize(Roles = "Admin")]
    public async Task<IActionResult> MarkAsPaid(Guid id)
    {
        var expense = await _context.Expenses.FindAsync(id);
        if (expense == null)
        {
            return NotFound("Expensa no encontrada.");
        }

        if (expense.IsPaid)
        {
            return BadRequest("Esta expensa ya fue pagada.");
        }

        expense.IsPaid = true;
        expense.PaidAt = DateTime.UtcNow;
        _context.Expenses.Update(expense);
        await _context.SaveChangesAsync();

        return Ok(new { message = $"Expensa '{expense.Title}' marcada como pagada." });
    }

    // --- Helper ---
    private ExpenseDto MapToDto(Expense e)
    {
        return new ExpenseDto
        {
            Id = e.Id,
            Title = e.Title,
            Description = e.Description,
            Amount = e.Amount,
            DueDate = e.DueDate,
            CreatedAt = e.CreatedAt,
            IsPaid = e.IsPaid,
            PaidAt = e.PaidAt,
            ResidentEmail = e.Resident?.Email ?? "N/A"
        };
    }
}