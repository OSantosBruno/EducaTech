using System.Data;
using System.Globalization;
using EducaTech.Application;
using Npgsql;

namespace EducaTech.Infrastructure;

public sealed class PersonalDataRepository(Database db) : IPersonalDataRepository
{
    public Task<PersonalDataHistory> History(Guid user, CancellationToken ct) => db.Read(async c =>
    {
        // Um snapshot mantém respostas, sessões e revisões coerentes entre as consultas do histórico.
        // Os resumos existentes continuam usando seus próprios repositórios e snapshots.
        await using var transaction = await c.BeginTransactionAsync(IsolationLevel.RepeatableRead, ct);
        await using (var readOnly = Database.Command(c, "SET TRANSACTION READ ONLY"))
            await readOnly.ExecuteNonQueryAsync(ct);

        var answers = await Read(c, user, """
            SELECT a.attempt_id,a.question_id,a.option_id
            FROM saai.answers a JOIN saai.attempts t ON t.id=a.attempt_id
            WHERE t.user_id=$1 ORDER BY t.submitted_at,t.id,a.question_id
            """, r => new PersonalAnswerDto(r.GetGuid(0), r.GetGuid(1), r.GetGuid(2)), ct);
        var drafts = await Read(c, user, """
            SELECT d.session_id,s.assessment_id,d.question_id,d.option_id
            FROM saai.assessment_drafts d JOIN saai.assessment_sessions s ON s.id=d.session_id
            WHERE s.user_id=$1 ORDER BY s.started_at,s.id,d.question_id
            """, r => new PersonalDraftDto(r.GetGuid(0), r.GetGuid(1), r.GetGuid(2), r.GetGuid(3)), ct);
        var sessions = await Read(c, user, """
            SELECT id,assessment_id,started_at,deadline,closed_at,attempt_id
            FROM saai.assessment_sessions WHERE user_id=$1 ORDER BY started_at,id
            """, r => new PersonalAssessmentSessionDto(r.GetGuid(0), r.GetGuid(1), r.GetFieldValue<DateTimeOffset>(2),
                r.GetFieldValue<DateTimeOffset>(3), Date(r, 4), r.IsDBNull(5) ? null : r.GetGuid(5)), ct);
        var topics = await Read(c, user, """
            SELECT id,course_id,title,created_at,last_post_at,hidden_at,hidden_reason
            FROM saai.forum_topics WHERE author_id=$1 ORDER BY created_at,id
            """, r => new PersonalForumTopicDto(r.GetGuid(0), r.GetGuid(1), r.GetString(2),
                r.GetFieldValue<DateTimeOffset>(3), r.GetFieldValue<DateTimeOffset>(4), Date(r, 5), Text(r, 6)), ct);
        var posts = await Read(c, user, """
            SELECT id,topic_id,body,created_at,edited_at,hidden_at,hidden_reason,content_format
            FROM saai.forum_posts WHERE author_id=$1 ORDER BY created_at,id
            """, r => new PersonalForumPostDto(r.GetGuid(0), r.GetGuid(1), r.GetString(2),
                r.GetFieldValue<DateTimeOffset>(3), Date(r, 4), Date(r, 5), Text(r, 6), r.GetString(7)), ct);
        var revisions = await Read(c, user, """
            SELECT r.id,r.post_id,r.body,r.replaced_at,r.content_format
            FROM saai.fn_personal_forum_revisions($1) r
            ORDER BY r.replaced_at,r.id
            """, r => new PersonalForumRevisionDto(r.GetInt64(0).ToString(CultureInfo.InvariantCulture),
                r.GetGuid(1), r.GetString(2), r.GetFieldValue<DateTimeOffset>(3), r.GetString(4)), ct);
        var progress = await Read(c, user, """
            SELECT lesson_id,learning_cycle,completed_at FROM saai.lesson_progress
            WHERE user_id=$1 ORDER BY completed_at,lesson_id,learning_cycle
            """, r => new PersonalLessonProgressDto(r.GetGuid(0), r.GetInt32(1), r.GetFieldValue<DateTimeOffset>(2)), ct);
        var reversals = await Read(c, user, """
            SELECT id,lesson_id,learning_cycle,completed_at,reverted_at FROM saai.lesson_completion_reversals
            WHERE user_id=$1 ORDER BY reverted_at,id
            """, r => new PersonalCompletionReversalDto(r.GetGuid(0), r.GetGuid(1), r.GetInt32(2),
                r.GetFieldValue<DateTimeOffset>(3), r.GetFieldValue<DateTimeOffset>(4)), ct);
        var records = await Read(c, user, """
            SELECT id,course_id,score,attendance,reason,created_at FROM saai.academic_adjustments
            WHERE user_id=$1 ORDER BY created_at,id
            """, r => new PersonalAcademicRecordDto(r.GetGuid(0), r.GetGuid(1), r.GetDecimal(2),
                r.IsDBNull(3) ? null : r.GetDecimal(3), r.GetString(4), r.GetFieldValue<DateTimeOffset>(5)), ct);
        var teaching = await Read(c, user,
            "SELECT course_id FROM saai.course_teachers WHERE user_id=$1 ORDER BY course_id", r => r.GetGuid(0), ct);
        var notices = await Read(c, user, """
            SELECT id,title,content,created_at FROM saai.announcements
            WHERE author_id=$1 ORDER BY created_at,id
            """, r => new PersonalNoticeDto(r.GetGuid(0), r.GetString(1), r.GetString(2), r.GetFieldValue<DateTimeOffset>(3)), ct);
        var events = await Read(c, user, """
            SELECT id,title,description,starts_at,ends_at FROM saai.calendar_events
            WHERE author_id=$1 ORDER BY starts_at,id
            """, r => new CalendarDto(r.GetGuid(0), r.GetString(1), r.GetString(2),
                r.GetFieldValue<DateTimeOffset>(3), r.GetFieldValue<DateTimeOffset>(4)), ct);
        var cohorts = await Read(c, user, """
            SELECT h.id,h.course_id,h.title,h.archived,m.joined_at,m.left_at
            FROM saai.cohort_members m JOIN saai.cohorts h ON h.id=m.cohort_id
            WHERE m.user_id=$1 ORDER BY m.joined_at,m.id
            """, r => new PersonalCohortMembershipDto(r.GetGuid(0), r.GetGuid(1), r.GetString(2), r.GetBoolean(3),
                r.GetFieldValue<DateTimeOffset>(4), Date(r, 5)), ct);
        var attendance = await Read(c, user, """
            SELECT r.id,m.id,h.id,h.course_id,m.starts_at,m.title,r.present,r.reason,r.created_at
            FROM saai.class_attendance_records r JOIN saai.class_meetings m ON m.id=r.meeting_id
            JOIN saai.cohorts h ON h.id=m.cohort_id
            WHERE r.user_id=$1 ORDER BY r.created_at,r.id
            """, r => new PersonalAttendanceDto(r.GetGuid(0), r.GetGuid(1), r.GetGuid(2), r.GetGuid(3),
                r.GetFieldValue<DateTimeOffset>(4), r.GetString(5), r.GetBoolean(6), r.GetString(7),
                r.GetFieldValue<DateTimeOffset>(8)), ct);
        var meetings = await Read(c, user, """
            SELECT id,cohort_id,starts_at,title,content,archived,created_at
            FROM saai.class_meetings WHERE created_by=$1 ORDER BY created_at,id
            """, r => new PersonalMeetingDto(r.GetGuid(0), r.GetGuid(1), r.GetFieldValue<DateTimeOffset>(2),
                r.GetString(3), r.GetString(4), r.GetBoolean(5), r.GetFieldValue<DateTimeOffset>(6)), ct);
        var attachments = await Read(c, user, """
            SELECT id,lesson_id,file_name,byte_length,archived,created_at
            FROM saai.lesson_attachments WHERE created_by=$1 ORDER BY created_at,id
            """, r => new LessonAttachmentDto(r.GetGuid(0), r.GetGuid(1), r.GetString(2), r.GetInt32(3),
                r.GetBoolean(4), r.GetFieldValue<DateTimeOffset>(5)), ct);
        var enrollmentChanges = await ReadEnrollmentChanges(c, user, ct);
        var dependents = await Read(c, user, """
            SELECT id,name,relationship,archived,created_at,updated_at FROM saai.fn_personal_dependents($1)
            ORDER BY created_at,id
            """, r => new DependentDto(r.GetGuid(0), r.GetString(1), Text(r, 2), r.GetBoolean(3),
                r.GetFieldValue<DateTimeOffset>(4), r.GetFieldValue<DateTimeOffset>(5)), ct);

        await transaction.CommitAsync(ct);
        return new PersonalDataHistory(answers, drafts, sessions, topics, posts, revisions, progress, reversals,
            records, teaching, notices, events, cohorts, attendance, meetings, attachments, enrollmentChanges, dependents);
    }, ct);

    public Task<IReadOnlyList<PersonalEnrollmentChangeDto>> EnrollmentChanges(Guid user, CancellationToken ct) =>
        db.Read(c => ReadEnrollmentChanges(c, user, ct), ct);

    private static Task<IReadOnlyList<PersonalEnrollmentChangeDto>> ReadEnrollmentChanges(
        NpgsqlConnection connection, Guid user, CancellationToken ct) => Read(connection, user, """
            SELECT id,enrollment_id,course_id,kind,occurred_at FROM (
                SELECT e.id,e.id AS enrollment_id,e.course_id,'enrolled'::text AS kind,e.enrolled_at AS occurred_at
                FROM saai.enrollments e JOIN saai.users u ON u.id=e.user_id AND u.active WHERE e.user_id=$1
                UNION ALL
                SELECT changes.id,e.id,e.course_id,changes.kind,changes.occurred_at
                FROM saai.enrollment_changes changes JOIN saai.enrollments e ON e.id=changes.enrollment_id
                JOIN saai.users u ON u.id=e.user_id AND u.active WHERE e.user_id=$1
            ) history ORDER BY occurred_at,id
            """, r => new PersonalEnrollmentChangeDto(r.GetGuid(0), r.GetGuid(1), r.GetGuid(2), r.GetString(3),
                r.GetFieldValue<DateTimeOffset>(4)), ct);

    private static async Task<IReadOnlyList<T>> Read<T>(NpgsqlConnection connection, Guid user, string sql,
        Func<NpgsqlDataReader, T> map, CancellationToken ct)
    {
        await using var command = Database.Command(connection, sql, user);
        await using var reader = await command.ExecuteReaderAsync(ct);
        List<T> result = [];
        while (await reader.ReadAsync(ct)) result.Add(map(reader));
        return result;
    }

    private static DateTimeOffset? Date(NpgsqlDataReader reader, int ordinal) =>
        reader.IsDBNull(ordinal) ? null : reader.GetFieldValue<DateTimeOffset>(ordinal);

    private static string? Text(NpgsqlDataReader reader, int ordinal) =>
        reader.IsDBNull(ordinal) ? null : reader.GetString(ordinal);
}
