CREATE TYPE "LessonMaterialType" AS ENUM ('VIDEO', 'PDF');

ALTER TABLE "course_lessons"
ADD COLUMN "material_type" "LessonMaterialType" NOT NULL DEFAULT 'VIDEO',
ADD COLUMN "material_url" TEXT;
