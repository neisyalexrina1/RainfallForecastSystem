package model;

import jakarta.persistence.*;
import java.sql.Timestamp;

/**
 * ForecastFeedback — User ratings (1–5 stars) on a ForecastLog.
 *
 * DB Table:
 *   CREATE TABLE ForecastFeedback (
 *       FeedbackID  INT IDENTITY PRIMARY KEY,
 *       UserID      INT NOT NULL REFERENCES Users(UserID),
 *       ForecastID  INT NOT NULL REFERENCES ForecastLogs(ForecastID),
 *       Rating      TINYINT NOT NULL CHECK (Rating BETWEEN 1 AND 5),
 *       Comment     NVARCHAR(500) NULL,
 *       CreatedAt   DATETIME DEFAULT GETDATE()
 *   );
 */
@Entity
@Table(name = "ForecastFeedback")
public class ForecastFeedback {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "FeedbackID")
    private int feedbackID;

    @Column(name = "UserID", nullable = false)
    private int userID;

    @Column(name = "ForecastID", nullable = false)
    private int forecastID;

    @Column(name = "Rating", nullable = false)
    private int rating; // 1–5

    @Column(name = "Comment", length = 500)
    private String comment;

    @Column(name = "CreatedAt")
    private Timestamp createdAt;

    public ForecastFeedback() {}

    // ── Getters / Setters ────────────────────────────────────────────────────

    public int getFeedbackID()              { return feedbackID; }
    public void setFeedbackID(int v)        { this.feedbackID = v; }

    public int getUserID()                  { return userID; }
    public void setUserID(int v)            { this.userID = v; }

    public int getForecastID()              { return forecastID; }
    public void setForecastID(int v)        { this.forecastID = v; }

    public int getRating()                  { return rating; }
    public void setRating(int v)            { this.rating = v; }

    public String getComment()              { return comment; }
    public void setComment(String v)        { this.comment = v; }

    public Timestamp getCreatedAt()         { return createdAt; }
    public void setCreatedAt(Timestamp v)   { this.createdAt = v; }
}
