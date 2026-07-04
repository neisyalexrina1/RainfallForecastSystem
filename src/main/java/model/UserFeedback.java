package model;

import jakarta.persistence.*;
import java.sql.Timestamp;

/**
 * UserFeedback — User-to-admin feedback/report messages.
 *
 * DB Table:
 *   CREATE TABLE UserFeedback (
 *       FeedbackID  INT IDENTITY(1,1) PRIMARY KEY,
 *       UserID      INT NOT NULL REFERENCES Users(UserID),
 *       Category    NVARCHAR(50)  NOT NULL DEFAULT 'General',
 *       Subject     NVARCHAR(200) NOT NULL,
 *       Content     NVARCHAR(MAX) NOT NULL,
 *       Status      NVARCHAR(20)  NOT NULL DEFAULT 'New',
 *       AdminNote   NVARCHAR(500) NULL,
 *       CreatedAt   DATETIME      NOT NULL DEFAULT GETDATE(),
 *       UpdatedAt   DATETIME      NULL
 *   );
 */
@Entity
@Table(name = "UserFeedback")
public class UserFeedback {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "FeedbackID")
    private int feedbackID;

    @Column(name = "UserID", nullable = false)
    private int userID;

    @Column(name = "Category", nullable = false, length = 50)
    private String category;

    @Column(name = "Subject", nullable = false, length = 200)
    private String subject;

    @Column(name = "Content", nullable = false, columnDefinition = "NVARCHAR(MAX)")
    private String content;

    @Column(name = "Status", nullable = false, length = 20)
    private String status; // 'New', 'Read', 'Resolved'

    @Column(name = "AdminNote", length = 500)
    private String adminNote;

    @Column(name = "CreatedAt")
    private Timestamp createdAt;

    @Column(name = "UpdatedAt")
    private Timestamp updatedAt;

    // Optional: join username for convenience in admin view
    @Transient
    private String username;

    public UserFeedback() {}

    // ── Getters / Setters ────────────────────────────────────────────────────

    public int getFeedbackID()              { return feedbackID; }
    public void setFeedbackID(int v)        { this.feedbackID = v; }

    public int getUserID()                  { return userID; }
    public void setUserID(int v)            { this.userID = v; }

    public String getCategory()             { return category; }
    public void setCategory(String v)       { this.category = v; }

    public String getSubject()              { return subject; }
    public void setSubject(String v)        { this.subject = v; }

    public String getContent()              { return content; }
    public void setContent(String v)        { this.content = v; }

    public String getStatus()               { return status; }
    public void setStatus(String v)         { this.status = v; }

    public String getAdminNote()            { return adminNote; }
    public void setAdminNote(String v)      { this.adminNote = v; }

    public Timestamp getCreatedAt()         { return createdAt; }
    public void setCreatedAt(Timestamp v)   { this.createdAt = v; }

    public Timestamp getUpdatedAt()         { return updatedAt; }
    public void setUpdatedAt(Timestamp v)   { this.updatedAt = v; }

    public String getUsername()             { return username; }
    public void setUsername(String v)       { this.username = v; }
}
