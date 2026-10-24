using System.Text.Json;
using Microsoft.EntityFrameworkCore;
using MobilityTicketing.Lecture07.Contracts;
using MobilityTicketing.Lecture07.Data;
using MobilityTicketing.Lecture07.Queries;

namespace MobilityTicketing.Lecture07.Commands;

public static class TripCommands
{
    public static Task<CancelResult> CancelAsync(string connection, string tripId, CancellationToken ct) =>
        DatabaseSession.WriteAsync(connection, $"trip:{tripId}", async db =>
        {
            var trip = await DatabaseSession.LockTripAsync(db, tripId, ct);
            if (trip is null) return CancelResult.NotFound;
            if (trip.Status == "Cancelled") return CancelResult.AlreadyCancelled;
            trip.Status = "Cancelled";
            return CancelResult.Cancelled;
        }, ct);

    public static Task<BookingResult> BookAsync(string connection, TimeProvider clock, string tripId,
        string requestId, CancellationToken ct) =>
        DatabaseSession.WriteAsync(connection, $"booking:{requestId}", async db =>
        {
            var booking = await db.Bookings.SingleOrDefaultAsync(b => b.RequestId == requestId, ct);
            if (booking is not null)
                return booking.TripId == tripId
                    ? new BookingResult(BookingStatus.AlreadyBooked, Receipt(booking))
                    : new BookingResult(BookingStatus.RequestConflict);

            var trip = await DatabaseSession.LockTripAsync(db, tripId, ct);
            if (trip is null) return new BookingResult(BookingStatus.NotFound);
            if (trip.Status != "Scheduled") return new BookingResult(BookingStatus.Cancelled);

            booking = new Booking { RequestId = requestId, TripId = tripId, BookedAtUtc = Now(clock) };
            db.Bookings.Add(booking);
            return new BookingResult(BookingStatus.Booked, Receipt(booking));
        }, ct);

    public static Task<PublishResult> PublishAsync(string connection, TimeProvider clock, ApplicationHooks hooks,
        string id, TimeWindow window, CancellationToken ct) =>
        DatabaseSession.WriteAsync(connection, $"plan:{id}", async db =>
        {
            var saved = await BoardQueries.PlanAsync(db, id, ct);
            if (saved is not null)
                return saved.Window == window ? PublishResult.AlreadyPublished : throw new SnapshotConflictException(id);

            var rows = await BoardQueries.LiveBoardAsync(db, window, ct);
            var plan = JsonSerializer.Serialize(new PublishedSnapshot(id, window, Now(clock), rows));
            await db.Database.ExecuteSqlInterpolatedAsync(
                $"insert into lab07.published_plans (id, plan) values ({id}, {plan}::jsonb)", ct);
            return PublishResult.Published;
        }, ct, hooks.BeforePublishCommit);

    private static BookingReceipt Receipt(Booking b) => new(b.RequestId, b.TripId, b.BookedAtUtc);

    private static DateTime Now(TimeProvider clock)
    {
        var now = clock.GetUtcNow().UtcDateTime;
        return now.AddTicks(-(now.Ticks % TimeSpan.TicksPerMicrosecond));
    }
}
