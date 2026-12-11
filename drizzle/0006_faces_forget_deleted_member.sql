-- When a member is deleted, faces.member_id becomes null (on delete set
-- null), but labeled_by stayed admin or auto. An admin face with no member
-- means "nobody to name", so the deleted member's faces never came back to
-- the unnamed groups, and the matcher left them alone. Before the row goes,
-- hand that member's faces back to nobody-decided, so an admin can name
-- them again.
CREATE FUNCTION faces_forget_deleted_member() RETURNS trigger
LANGUAGE plpgsql AS $$
BEGIN
  UPDATE faces
     SET member_id = NULL, labeled_by = NULL, labeled_at = NULL
   WHERE member_id = OLD.id;
  RETURN OLD;
END
$$;--> statement-breakpoint
CREATE TRIGGER faces_forget_deleted_member
  BEFORE DELETE ON users
  FOR EACH ROW EXECUTE FUNCTION faces_forget_deleted_member();--> statement-breakpoint
-- Faces the matcher named after a member already deleted. The matcher never
-- writes auto without a member, so these are all such faces. Admin faces
-- with no member cannot be told apart from "nobody to name" and stay.
UPDATE faces SET labeled_by = NULL, labeled_at = NULL
 WHERE labeled_by = 'auto' AND member_id IS NULL;
