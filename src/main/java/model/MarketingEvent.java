package model;

import jakarta.persistence.*;
import java.sql.Date;

@Entity
@Table(name = "MarketingEvents")
public class MarketingEvent {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "EventID")
    private int eventID;

    @Column(name = "EventName", nullable = false, length = 100)
    private String eventName;

    @Column(name = "EventDate", nullable = false)
    private Date eventDate;

    @Column(name = "EventType", nullable = false, length = 30)
    private String eventType; // 'holiday','typhoon','el_nino','la_nina','flood','event'

    public MarketingEvent() {
    }

    public int getEventID() {
        return eventID;
    }

    public String getEventName() {
        return eventName;
    }

    public void setEventName(String eventName) {
        this.eventName = eventName;
    }

    public Date getEventDate() {
        return eventDate;
    }

    public void setEventDate(Date eventDate) {
        this.eventDate = eventDate;
    }

    public String getEventType() {
        return eventType;
    }

    public void setEventType(String eventType) {
        this.eventType = eventType;
    }
}
