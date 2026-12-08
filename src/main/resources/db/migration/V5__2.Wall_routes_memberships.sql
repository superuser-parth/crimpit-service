-- Memberships own gym-level roles. User IDs are logical references to api-gateway.
CREATE TABLE gym_memberships (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  gym_id BIGINT NOT NULL,
  user_id VARCHAR(64) NOT NULL,
  role VARCHAR(16) NOT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_membership_gym FOREIGN KEY (gym_id) REFERENCES gyms(id) ON DELETE CASCADE,
  CONSTRAINT uq_gym_membership UNIQUE (gym_id, user_id),
  CONSTRAINT chk_membership_role CHECK (role IN ('MEMBER', 'ADMIN'))
);

CREATE TABLE walls (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  gym_id BIGINT NOT NULL,
  angle DECIMAL(5,2),
  photo_url VARCHAR(1000),
  status VARCHAR(16) NOT NULL DEFAULT 'ACTIVE',
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_wall_gym FOREIGN KEY (gym_id) REFERENCES gyms(id) ON DELETE CASCADE,
  CONSTRAINT chk_wall_status CHECK (status IN ('ACTIVE', 'ARCHIVED')),
  INDEX idx_walls_gym_status (gym_id, status)
);

-- Preserve pre-wall routes by creating one wall from each legacy gym's existing gym name/location.
INSERT INTO walls (gym_id, photo_url, status)
SELECT g.id, NULL, 'ACTIVE'
FROM gyms g
WHERE EXISTS (SELECT 1 FROM routes r WHERE r.gym_id = g.id);

ALTER TABLE routes
  ADD COLUMN wall_id BIGINT NULL,
  ADD COLUMN submitted_by_user_id VARCHAR(64) NULL,
  ADD COLUMN grade_french VARCHAR(16) NULL,
  ADD COLUMN grade_american VARCHAR(16) NULL,
  ADD COLUMN status VARCHAR(24) NOT NULL DEFAULT 'ACTIVE',
  ADD COLUMN reviewed_by_user_id VARCHAR(64) NULL,
  ADD COLUMN rejection_reason VARCHAR(1000) NULL;

UPDATE routes r
JOIN walls w ON w.gym_id = r.gym_id
SET r.wall_id = w.id,
    r.status = CASE WHEN r.is_active THEN 'ACTIVE' ELSE 'ARCHIVED' END;

ALTER TABLE routes
  MODIFY COLUMN wall_id BIGINT NOT NULL,
  ADD CONSTRAINT fk_route_wall FOREIGN KEY (wall_id) REFERENCES walls(id) ON DELETE CASCADE,
  ADD CONSTRAINT chk_route_status CHECK (status IN ('DRAFT', 'PENDING_APPROVAL', 'REJECTED', 'ACTIVE', 'ARCHIVED')),
  ADD INDEX idx_routes_wall_status (wall_id, status);

CREATE TABLE sends (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  route_id BIGINT NOT NULL,
  user_id VARCHAR(64) NOT NULL,
  attempts INT NOT NULL DEFAULT 1,
  sent_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_send_route FOREIGN KEY (route_id) REFERENCES routes(id) ON DELETE CASCADE,
  CONSTRAINT chk_send_attempts CHECK (attempts > 0),
  INDEX idx_sends_user_route (user_id, route_id)
);
