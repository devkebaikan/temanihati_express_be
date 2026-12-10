CREATE TYPE "InvoiceStatus" AS ENUM (
  'PENDING',
  'WAITING_VERIFICATION',
  'PAID',
  'REJECTED',
  'CANCELLED'
);

CREATE TYPE "InvoiceTargetType" AS ENUM ('COURSE', 'EVENT');

DELETE FROM "kabar_hati_logs" AS logs
USING "users" AS users
WHERE logs."user_id" = users."id"
  AND users."email" = 'rani@gmail.com'
  AND logs."mood"::text IN ('FAR', 'SCATTERED', 'PRESENT', 'DEEPLY_PRESENT');

ALTER TABLE "enrollments"
ADD COLUMN "notes" TEXT,
ADD COLUMN "participant_age" INTEGER,
ADD COLUMN "participant_city" TEXT,
ADD COLUMN "participant_email" TEXT,
ADD COLUMN "participant_name" TEXT,
ADD COLUMN "participant_whatsapp" TEXT,
ADD COLUMN "status" "TicketStatus" NOT NULL DEFAULT 'PAID';

ALTER TABLE "event_tickets"
ADD COLUMN "notes" TEXT,
ADD COLUMN "participant_age" INTEGER,
ADD COLUMN "participant_city" TEXT,
ADD COLUMN "participant_email" TEXT;

CREATE TABLE "mood_quotes" (
  "id" UUID NOT NULL,
  "mood" "KabarHatiMood" NOT NULL,
  "motivation_text" TEXT NOT NULL,
  "hadith_text" TEXT NOT NULL,
  "hadith_source" TEXT NOT NULL,
  "is_active" BOOLEAN NOT NULL DEFAULT true,
  "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
  "updated_at" TIMESTAMPTZ NOT NULL,
  CONSTRAINT "mood_quotes_pkey" PRIMARY KEY ("id")
);

CREATE TABLE "invoices" (
  "id" UUID NOT NULL,
  "invoice_code" TEXT NOT NULL,
  "user_id" UUID NOT NULL,
  "target_type" "InvoiceTargetType" NOT NULL,
  "course_id" UUID,
  "event_id" UUID,
  "enrollment_id" UUID,
  "ticket_id" UUID,
  "item_title" TEXT NOT NULL,
  "participant_name" TEXT NOT NULL,
  "participant_email" TEXT NOT NULL,
  "participant_whatsapp" TEXT NOT NULL,
  "amount_idr" INTEGER NOT NULL,
  "payment_method" TEXT NOT NULL DEFAULT 'MANUAL_TRANSFER',
  "payment_proof_url" TEXT,
  "proof_uploaded_at" TIMESTAMPTZ,
  "status" "InvoiceStatus" NOT NULL DEFAULT 'PENDING',
  "admin_note" TEXT,
  "midtrans_snap_token" TEXT,
  "midtrans_snap_url" TEXT,
  "expires_at" TIMESTAMPTZ,
  "paid_at" TIMESTAMPTZ,
  "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
  "updated_at" TIMESTAMPTZ NOT NULL,
  CONSTRAINT "invoices_pkey" PRIMARY KEY ("id")
);

CREATE TABLE "home_event_modals" (
  "id" UUID NOT NULL,
  "key" TEXT NOT NULL DEFAULT 'home_event_modal',
  "is_active" BOOLEAN NOT NULL DEFAULT false,
  "event_id" UUID,
  "custom_badge" TEXT,
  "custom_cta_text" TEXT,
  "updated_at" TIMESTAMPTZ NOT NULL,
  CONSTRAINT "home_event_modals_pkey" PRIMARY KEY ("id")
);

CREATE INDEX "mood_quotes_mood_is_active_idx"
ON "mood_quotes"("mood", "is_active");

CREATE UNIQUE INDEX "invoices_invoice_code_key"
ON "invoices"("invoice_code");

CREATE UNIQUE INDEX "invoices_enrollment_id_key"
ON "invoices"("enrollment_id");

CREATE UNIQUE INDEX "invoices_ticket_id_key"
ON "invoices"("ticket_id");

CREATE INDEX "invoices_user_id_status_idx"
ON "invoices"("user_id", "status");

CREATE INDEX "invoices_status_created_at_idx"
ON "invoices"("status", "created_at");

CREATE UNIQUE INDEX "home_event_modals_key_key"
ON "home_event_modals"("key");

ALTER TABLE "invoices"
ADD CONSTRAINT "invoices_user_id_fkey"
FOREIGN KEY ("user_id") REFERENCES "users"("id")
ON DELETE CASCADE ON UPDATE CASCADE;

ALTER TABLE "invoices"
ADD CONSTRAINT "invoices_course_id_fkey"
FOREIGN KEY ("course_id") REFERENCES "courses"("id")
ON DELETE SET NULL ON UPDATE CASCADE;

ALTER TABLE "invoices"
ADD CONSTRAINT "invoices_event_id_fkey"
FOREIGN KEY ("event_id") REFERENCES "events"("id")
ON DELETE SET NULL ON UPDATE CASCADE;

ALTER TABLE "invoices"
ADD CONSTRAINT "invoices_enrollment_id_fkey"
FOREIGN KEY ("enrollment_id") REFERENCES "enrollments"("id")
ON DELETE SET NULL ON UPDATE CASCADE;

ALTER TABLE "invoices"
ADD CONSTRAINT "invoices_ticket_id_fkey"
FOREIGN KEY ("ticket_id") REFERENCES "event_tickets"("id")
ON DELETE SET NULL ON UPDATE CASCADE;

ALTER TABLE "home_event_modals"
ADD CONSTRAINT "home_event_modals_event_id_fkey"
FOREIGN KEY ("event_id") REFERENCES "events"("id")
ON DELETE SET NULL ON UPDATE CASCADE;
