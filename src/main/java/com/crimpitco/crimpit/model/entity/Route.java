package com.crimpitco.crimpit.model.entity;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.Setter;
import lombok.NoArgsConstructor;
import org.hibernate.annotations.SQLDelete;
import org.hibernate.annotations.SQLRestriction;
import org.hibernate.annotations.CreationTimestamp;

import java.time.LocalDateTime;
import java.util.HashSet;
import java.util.Set;
import java.math.BigDecimal;

@Entity
@Table(name = "routes")
@Getter @Setter @NoArgsConstructor
// The Magic for Soft Deletes:
@SQLDelete(sql = "UPDATE routes SET is_active = false WHERE id = ?")
@SQLRestriction("is_active = true")
public class Route {

    public enum Status { DRAFT, PENDING_APPROVAL, REJECTED, ACTIVE, ARCHIVED }

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    private String name; // Optional

    private String setterName;

    private String imageUrl;       // S3 Link
    private String officialBetaUrl; // S3 Link

    @Column(name = "is_active")
    private boolean isActive = true;

    // Many Routes belong to One Gym
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "gym_id", nullable = false)
    private Gym gym;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "wall_id", nullable = false)
    private Wall wall;

    @Column(name = "submitted_by_user_id", length = 64)
    private String submittedByUserId;

    @Column(name = "grade_french", length = 16)
    private String gradeFrench;

    @Column(name = "grade_american", length = 16)
    private String gradeAmerican;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 24)
    private Status status = Status.ACTIVE;

    @Column(name = "reviewed_by_user_id", length = 64)
    private String reviewedByUserId;

    @Column(name = "rejection_reason", length = 1000)
    private String rejectionReason;

    // Many-to-Many with Tags
    @ManyToMany(fetch = FetchType.LAZY)
    @JoinTable(
            name = "route_tags",
            joinColumns = @JoinColumn(name = "route_id"),
            inverseJoinColumns = @JoinColumn(name = "tag_id")
    )
    private Set<Tag> tags = new HashSet<>();

    @CreationTimestamp
    @Column(updatable = false)
    private LocalDateTime createdAt;

    // Helper method to add tags safely
    public void addTag(Tag tag) {
        this.tags.add(tag);
        tag.getRoutes().add(this);
    }
}
