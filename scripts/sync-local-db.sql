-- Idempotent local repair script for databases that predate the expanded schema.
-- This intentionally avoids dropping old columns/tables so existing scraped data is preserved.

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'RequirementTier') THEN
    CREATE TYPE "RequirementTier" AS ENUM ('MINIMUM', 'RECOMMENDED');
  END IF;

  IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'BenchmarkSourceType') THEN
    CREATE TYPE "BenchmarkSourceType" AS ENUM ('WEBSITE', 'API', 'USER', 'MANUAL');
  END IF;

  IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'BenchmarkSubmitterType') THEN
    CREATE TYPE "BenchmarkSubmitterType" AS ENUM ('SCRAPED', 'USER', 'CURATED');
  END IF;

  IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'CompatibilityVerdict') THEN
    CREATE TYPE "CompatibilityVerdict" AS ENUM ('UNPLAYABLE', 'BELOW_MINIMUM', 'MINIMUM', 'RECOMMENDED', 'EXCELLENT', 'UNKNOWN');
  END IF;

  IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'ScrapeJobKind') THEN
    CREATE TYPE "ScrapeJobKind" AS ENUM ('GPU_CATALOG', 'CPU_CATALOG', 'GAME_CATALOG', 'GAME_REQUIREMENTS', 'BENCHMARKS');
  END IF;

  IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'ScrapeJobStatus') THEN
    CREATE TYPE "ScrapeJobStatus" AS ENUM ('PENDING', 'RUNNING', 'SUCCEEDED', 'FAILED', 'PARTIAL');
  END IF;

  IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'ScrapeLogLevel') THEN
    CREATE TYPE "ScrapeLogLevel" AS ENUM ('DEBUG', 'INFO', 'WARN', 'ERROR');
  END IF;
END $$;

ALTER TABLE "Game" ADD COLUMN IF NOT EXISTS "developerName" TEXT;
ALTER TABLE "Game" ADD COLUMN IF NOT EXISTS "publisherName" TEXT;
ALTER TABLE "Game" ADD COLUMN IF NOT EXISTS "description" TEXT;
ALTER TABLE "Game" ADD COLUMN IF NOT EXISTS "websiteUrl" TEXT;
ALTER TABLE "Game" ADD COLUMN IF NOT EXISTS "coverImageUrl" TEXT;
ALTER TABLE "Game" ADD COLUMN IF NOT EXISTS "rawMetadata" JSONB;

DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name = 'Game' AND column_name = 'developer') THEN
    UPDATE "Game" SET "developerName" = COALESCE("developerName", "developer");
  END IF;

  IF EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name = 'Game' AND column_name = 'publisher') THEN
    UPDATE "Game" SET "publisherName" = COALESCE("publisherName", "publisher");
  END IF;
END $$;

ALTER TABLE "GPU" ADD COLUMN IF NOT EXISTS "manufacturer" TEXT;
ALTER TABLE "GPU" ADD COLUMN IF NOT EXISTS "architecture" TEXT;
ALTER TABLE "GPU" ADD COLUMN IF NOT EXISTS "boostClockMHz" INTEGER;
ALTER TABLE "GPU" ADD COLUMN IF NOT EXISTS "vulkan" TEXT;
ALTER TABLE "GPU" ADD COLUMN IF NOT EXISTS "cuda" TEXT;
ALTER TABLE "GPU" ADD COLUMN IF NOT EXISTS "shaderModel" TEXT;
ALTER TABLE "GPU" ADD COLUMN IF NOT EXISTS "memoryType" TEXT;
ALTER TABLE "GPU" ADD COLUMN IF NOT EXISTS "memoryBusBits" INTEGER;
ALTER TABLE "GPU" ADD COLUMN IF NOT EXISTS "bandwidthGbps" DOUBLE PRECISION;
ALTER TABLE "GPU" ADD COLUMN IF NOT EXISTS "performanceRank" INTEGER;
ALTER TABLE "GPU" ADD COLUMN IF NOT EXISTS "performanceScore" DOUBLE PRECISION;
ALTER TABLE "GPU" ADD COLUMN IF NOT EXISTS "rawMetadata" JSONB;
ALTER TABLE "GPU" ADD COLUMN IF NOT EXISTS "lastScrapedAt" TIMESTAMP(3);
ALTER TABLE "GPU" ADD COLUMN IF NOT EXISTS "updatedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP;

DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name = 'GPU' AND column_name = 'rank') THEN
    UPDATE "GPU" SET "performanceRank" = COALESCE("performanceRank", "rank");
  END IF;

  IF EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name = 'GPU' AND column_name = 'score') THEN
    UPDATE "GPU" SET "performanceScore" = COALESCE("performanceScore", "score");
  END IF;
END $$;

ALTER TABLE "CPU" ADD COLUMN IF NOT EXISTS "manufacturer" TEXT;
ALTER TABLE "CPU" ADD COLUMN IF NOT EXISTS "architecture" TEXT;
ALTER TABLE "CPU" ADD COLUMN IF NOT EXISTS "boostClockGHz" DOUBLE PRECISION;
ALTER TABLE "CPU" ADD COLUMN IF NOT EXISTS "gamingScore" DOUBLE PRECISION;
ALTER TABLE "CPU" ADD COLUMN IF NOT EXISTS "desktopScore" DOUBLE PRECISION;
ALTER TABLE "CPU" ADD COLUMN IF NOT EXISTS "performanceRank" INTEGER;
ALTER TABLE "CPU" ADD COLUMN IF NOT EXISTS "performanceScore" DOUBLE PRECISION;
ALTER TABLE "CPU" ADD COLUMN IF NOT EXISTS "rawMetadata" JSONB;
ALTER TABLE "CPU" ADD COLUMN IF NOT EXISTS "lastScrapedAt" TIMESTAMP(3);
ALTER TABLE "CPU" ADD COLUMN IF NOT EXISTS "updatedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP;

DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name = 'CPU' AND column_name = 'rank') THEN
    UPDATE "CPU" SET "performanceRank" = COALESCE("performanceRank", "rank");
  END IF;

  IF EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name = 'CPU' AND column_name = 'score') THEN
    UPDATE "CPU" SET "performanceScore" = COALESCE("performanceScore", "score");
  END IF;
END $$;

CREATE TABLE IF NOT EXISTS "BenchmarkSource" (
  "id" TEXT NOT NULL,
  "name" TEXT NOT NULL,
  "slug" TEXT NOT NULL,
  "type" "BenchmarkSourceType" NOT NULL,
  "baseUrl" TEXT,
  "reliabilityWeight" DOUBLE PRECISION NOT NULL DEFAULT 1,
  "notes" TEXT,
  "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  "updatedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT "BenchmarkSource_pkey" PRIMARY KEY ("id")
);

CREATE TABLE IF NOT EXISTS "ScrapeJob" (
  "id" TEXT NOT NULL,
  "sourceId" TEXT,
  "kind" "ScrapeJobKind" NOT NULL,
  "status" "ScrapeJobStatus" NOT NULL DEFAULT 'PENDING',
  "targetUrl" TEXT,
  "startedAt" TIMESTAMP(3),
  "finishedAt" TIMESTAMP(3),
  "recordsFound" INTEGER NOT NULL DEFAULT 0,
  "recordsImported" INTEGER NOT NULL DEFAULT 0,
  "recordsFailed" INTEGER NOT NULL DEFAULT 0,
  "errorMessage" TEXT,
  "metadata" JSONB,
  "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  "updatedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT "ScrapeJob_pkey" PRIMARY KEY ("id")
);

CREATE TABLE IF NOT EXISTS "BenchmarkRun" (
  "id" TEXT NOT NULL,
  "sourceId" TEXT NOT NULL,
  "scrapeJobId" TEXT,
  "sourceRunKey" TEXT,
  "capturedAt" TIMESTAMP(3) NOT NULL,
  "notes" TEXT,
  "rawPayload" JSONB,
  "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT "BenchmarkRun_pkey" PRIMARY KEY ("id")
);

CREATE TABLE IF NOT EXISTS "ScrapeJobLog" (
  "id" TEXT NOT NULL,
  "scrapeJobId" TEXT NOT NULL,
  "level" "ScrapeLogLevel" NOT NULL,
  "message" TEXT NOT NULL,
  "context" JSONB,
  "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT "ScrapeJobLog_pkey" PRIMARY KEY ("id")
);

ALTER TABLE "GameRequirement" ADD COLUMN IF NOT EXISTS "sourceId" TEXT;
ALTER TABLE "GameRequirement" ADD COLUMN IF NOT EXISTS "tier" "RequirementTier";
ALTER TABLE "GameRequirement" ADD COLUMN IF NOT EXISTS "cpuId" TEXT;
ALTER TABLE "GameRequirement" ADD COLUMN IF NOT EXISTS "gpuId" TEXT;
ALTER TABLE "GameRequirement" ADD COLUMN IF NOT EXISTS "rawCpuName" TEXT;
ALTER TABLE "GameRequirement" ADD COLUMN IF NOT EXISTS "rawGpuName" TEXT;
ALTER TABLE "GameRequirement" ADD COLUMN IF NOT EXISTS "vramGB" INTEGER;
ALTER TABLE "GameRequirement" ADD COLUMN IF NOT EXISTS "storageGB" INTEGER;
ALTER TABLE "GameRequirement" ADD COLUMN IF NOT EXISTS "os" TEXT;
ALTER TABLE "GameRequirement" ADD COLUMN IF NOT EXISTS "rawPayload" JSONB;
ALTER TABLE "GameRequirement" ADD COLUMN IF NOT EXISTS "capturedAt" TIMESTAMP(3);
ALTER TABLE "GameRequirement" ADD COLUMN IF NOT EXISTS "updatedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP;
ALTER TABLE "GameRequirement" ALTER COLUMN "ramGB" DROP NOT NULL;

DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name = 'GameRequirement' AND column_name = 'type') THEN
    UPDATE "GameRequirement"
    SET "tier" = COALESCE(
      "tier",
      CASE
        WHEN "type"::TEXT = 'recommended' THEN 'RECOMMENDED'::"RequirementTier"
        ELSE 'MINIMUM'::"RequirementTier"
      END
    );
  END IF;

  IF EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name = 'GameRequirement' AND column_name = 'cpuName') THEN
    UPDATE "GameRequirement" SET "rawCpuName" = COALESCE("rawCpuName", "cpuName");
  END IF;

  IF EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name = 'GameRequirement' AND column_name = 'gpuName') THEN
    UPDATE "GameRequirement" SET "rawGpuName" = COALESCE("rawGpuName", "gpuName");
  END IF;
END $$;

UPDATE "GameRequirement" SET "tier" = 'MINIMUM' WHERE "tier" IS NULL;
UPDATE "GameRequirement" SET "rawCpuName" = '' WHERE "rawCpuName" IS NULL;
UPDATE "GameRequirement" SET "rawGpuName" = '' WHERE "rawGpuName" IS NULL;
ALTER TABLE "GameRequirement" ALTER COLUMN "tier" SET NOT NULL;
ALTER TABLE "GameRequirement" ALTER COLUMN "rawCpuName" SET NOT NULL;
ALTER TABLE "GameRequirement" ALTER COLUMN "rawGpuName" SET NOT NULL;

DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name = 'GameRequirement' AND column_name = 'type') THEN
    ALTER TABLE "GameRequirement" ALTER COLUMN "type" DROP NOT NULL;
  END IF;

  IF EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name = 'GameRequirement' AND column_name = 'cpuName') THEN
    ALTER TABLE "GameRequirement" ALTER COLUMN "cpuName" DROP NOT NULL;
  END IF;

  IF EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name = 'GameRequirement' AND column_name = 'gpuName') THEN
    ALTER TABLE "GameRequirement" ALTER COLUMN "gpuName" DROP NOT NULL;
  END IF;
END $$;

DO $$
BEGIN
  IF to_regclass('"Benchmark"') IS NOT NULL AND to_regclass('"GameGpuBenchmark"') IS NULL THEN
    ALTER TABLE "Benchmark" RENAME TO "GameGpuBenchmark";
  END IF;
END $$;

CREATE TABLE IF NOT EXISTS "GameGpuBenchmark" (
  "id" TEXT NOT NULL,
  "gameId" TEXT NOT NULL,
  "gpuId" TEXT NOT NULL,
  "cpuId" TEXT,
  "resolution" TEXT NOT NULL,
  "graphicsPreset" TEXT NOT NULL,
  "averageFps" DOUBLE PRECISION NOT NULL,
  "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT "GameGpuBenchmark_pkey" PRIMARY KEY ("id")
);

DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name = 'GameGpuBenchmark' AND column_name = 'avgFps') THEN
    ALTER TABLE "GameGpuBenchmark" RENAME COLUMN "avgFps" TO "averageFps";
  END IF;

  IF EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name = 'GameGpuBenchmark' AND column_name = 'setting') THEN
    ALTER TABLE "GameGpuBenchmark" RENAME COLUMN "setting" TO "graphicsPreset";
  END IF;
END $$;

ALTER TABLE "GameGpuBenchmark" ADD COLUMN IF NOT EXISTS "benchmarkRunId" TEXT;
ALTER TABLE "GameGpuBenchmark" ADD COLUMN IF NOT EXISTS "submitterType" "BenchmarkSubmitterType" NOT NULL DEFAULT 'SCRAPED';
ALTER TABLE "GameGpuBenchmark" ADD COLUMN IF NOT EXISTS "submittedBy" TEXT;
ALTER TABLE "GameGpuBenchmark" ADD COLUMN IF NOT EXISTS "minimumFps" DOUBLE PRECISION;
ALTER TABLE "GameGpuBenchmark" ADD COLUMN IF NOT EXISTS "onePercentLowFps" DOUBLE PRECISION;
ALTER TABLE "GameGpuBenchmark" ADD COLUMN IF NOT EXISTS "driverVersion" TEXT;
ALTER TABLE "GameGpuBenchmark" ADD COLUMN IF NOT EXISTS "operatingSystem" TEXT;
ALTER TABLE "GameGpuBenchmark" ADD COLUMN IF NOT EXISTS "notes" TEXT;
ALTER TABLE "GameGpuBenchmark" ADD COLUMN IF NOT EXISTS "rawPayload" JSONB;
ALTER TABLE "GameGpuBenchmark" ADD COLUMN IF NOT EXISTS "capturedAt" TIMESTAMP(3);
ALTER TABLE "GameGpuBenchmark" ADD COLUMN IF NOT EXISTS "updatedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP;
ALTER TABLE "GameGpuBenchmark" ALTER COLUMN "cpuId" DROP NOT NULL;

CREATE TABLE IF NOT EXISTS "CompatibilitySnapshot" (
  "id" TEXT NOT NULL,
  "gameId" TEXT NOT NULL,
  "gpuId" TEXT NOT NULL,
  "cpuId" TEXT,
  "generatedFromBenchmarkId" TEXT,
  "ramGB" INTEGER,
  "resolution" TEXT,
  "graphicsPreset" TEXT,
  "verdict" "CompatibilityVerdict" NOT NULL,
  "estimatedFps" DOUBLE PRECISION,
  "bottleneck" TEXT,
  "notes" TEXT,
  "inputSnapshot" JSONB,
  "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT "CompatibilitySnapshot_pkey" PRIMARY KEY ("id")
);

CREATE UNIQUE INDEX IF NOT EXISTS "BenchmarkSource_slug_key" ON "BenchmarkSource"("slug");
CREATE UNIQUE INDEX IF NOT EXISTS "BenchmarkRun_sourceId_sourceRunKey_key" ON "BenchmarkRun"("sourceId", "sourceRunKey");
CREATE INDEX IF NOT EXISTS "Game_name_idx" ON "Game"("name");
CREATE INDEX IF NOT EXISTS "Game_updatedAt_idx" ON "Game"("updatedAt");
CREATE INDEX IF NOT EXISTS "GPU_name_idx" ON "GPU"("name");
CREATE INDEX IF NOT EXISTS "GPU_manufacturer_idx" ON "GPU"("manufacturer");
CREATE INDEX IF NOT EXISTS "GPU_performanceRank_idx" ON "GPU"("performanceRank");
CREATE INDEX IF NOT EXISTS "GPU_updatedAt_idx" ON "GPU"("updatedAt");
CREATE INDEX IF NOT EXISTS "CPU_name_idx" ON "CPU"("name");
CREATE INDEX IF NOT EXISTS "CPU_manufacturer_idx" ON "CPU"("manufacturer");
CREATE INDEX IF NOT EXISTS "CPU_performanceRank_idx" ON "CPU"("performanceRank");
CREATE INDEX IF NOT EXISTS "CPU_updatedAt_idx" ON "CPU"("updatedAt");
CREATE INDEX IF NOT EXISTS "GameRequirement_gameId_tier_idx" ON "GameRequirement"("gameId", "tier");
CREATE INDEX IF NOT EXISTS "GameRequirement_cpuId_idx" ON "GameRequirement"("cpuId");
CREATE INDEX IF NOT EXISTS "GameRequirement_gpuId_idx" ON "GameRequirement"("gpuId");
CREATE INDEX IF NOT EXISTS "GameRequirement_sourceId_capturedAt_idx" ON "GameRequirement"("sourceId", "capturedAt");
CREATE INDEX IF NOT EXISTS "BenchmarkSource_name_idx" ON "BenchmarkSource"("name");
CREATE INDEX IF NOT EXISTS "BenchmarkSource_type_idx" ON "BenchmarkSource"("type");
CREATE INDEX IF NOT EXISTS "BenchmarkRun_sourceId_capturedAt_idx" ON "BenchmarkRun"("sourceId", "capturedAt");
CREATE INDEX IF NOT EXISTS "BenchmarkRun_scrapeJobId_idx" ON "BenchmarkRun"("scrapeJobId");
CREATE INDEX IF NOT EXISTS "BenchmarkRun_createdAt_idx" ON "BenchmarkRun"("createdAt");
CREATE INDEX IF NOT EXISTS "GameGpuBenchmark_gameId_gpuId_idx" ON "GameGpuBenchmark"("gameId", "gpuId");
CREATE INDEX IF NOT EXISTS "GameGpuBenchmark_gameId_resolution_graphicsPreset_idx" ON "GameGpuBenchmark"("gameId", "resolution", "graphicsPreset");
CREATE INDEX IF NOT EXISTS "GameGpuBenchmark_gpuId_createdAt_idx" ON "GameGpuBenchmark"("gpuId", "createdAt");
CREATE INDEX IF NOT EXISTS "GameGpuBenchmark_cpuId_idx" ON "GameGpuBenchmark"("cpuId");
CREATE INDEX IF NOT EXISTS "GameGpuBenchmark_benchmarkRunId_idx" ON "GameGpuBenchmark"("benchmarkRunId");
CREATE INDEX IF NOT EXISTS "GameGpuBenchmark_submitterType_createdAt_idx" ON "GameGpuBenchmark"("submitterType", "createdAt");
CREATE INDEX IF NOT EXISTS "CompatibilitySnapshot_gameId_gpuId_cpuId_idx" ON "CompatibilitySnapshot"("gameId", "gpuId", "cpuId");
CREATE INDEX IF NOT EXISTS "CompatibilitySnapshot_verdict_idx" ON "CompatibilitySnapshot"("verdict");
CREATE INDEX IF NOT EXISTS "CompatibilitySnapshot_createdAt_idx" ON "CompatibilitySnapshot"("createdAt");
CREATE INDEX IF NOT EXISTS "ScrapeJob_sourceId_createdAt_idx" ON "ScrapeJob"("sourceId", "createdAt");
CREATE INDEX IF NOT EXISTS "ScrapeJob_status_createdAt_idx" ON "ScrapeJob"("status", "createdAt");
CREATE INDEX IF NOT EXISTS "ScrapeJob_kind_createdAt_idx" ON "ScrapeJob"("kind", "createdAt");
CREATE INDEX IF NOT EXISTS "ScrapeJobLog_scrapeJobId_createdAt_idx" ON "ScrapeJobLog"("scrapeJobId", "createdAt");
CREATE INDEX IF NOT EXISTS "ScrapeJobLog_level_createdAt_idx" ON "ScrapeJobLog"("level", "createdAt");

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'GameRequirement_sourceId_fkey') THEN
    ALTER TABLE "GameRequirement" ADD CONSTRAINT "GameRequirement_sourceId_fkey" FOREIGN KEY ("sourceId") REFERENCES "BenchmarkSource"("id") ON DELETE SET NULL ON UPDATE CASCADE;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'GameRequirement_cpuId_fkey') THEN
    ALTER TABLE "GameRequirement" ADD CONSTRAINT "GameRequirement_cpuId_fkey" FOREIGN KEY ("cpuId") REFERENCES "CPU"("id") ON DELETE SET NULL ON UPDATE CASCADE;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'GameRequirement_gpuId_fkey') THEN
    ALTER TABLE "GameRequirement" ADD CONSTRAINT "GameRequirement_gpuId_fkey" FOREIGN KEY ("gpuId") REFERENCES "GPU"("id") ON DELETE SET NULL ON UPDATE CASCADE;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'BenchmarkRun_sourceId_fkey') THEN
    ALTER TABLE "BenchmarkRun" ADD CONSTRAINT "BenchmarkRun_sourceId_fkey" FOREIGN KEY ("sourceId") REFERENCES "BenchmarkSource"("id") ON DELETE RESTRICT ON UPDATE CASCADE;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'BenchmarkRun_scrapeJobId_fkey') THEN
    ALTER TABLE "BenchmarkRun" ADD CONSTRAINT "BenchmarkRun_scrapeJobId_fkey" FOREIGN KEY ("scrapeJobId") REFERENCES "ScrapeJob"("id") ON DELETE SET NULL ON UPDATE CASCADE;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'GameGpuBenchmark_benchmarkRunId_fkey') THEN
    ALTER TABLE "GameGpuBenchmark" ADD CONSTRAINT "GameGpuBenchmark_benchmarkRunId_fkey" FOREIGN KEY ("benchmarkRunId") REFERENCES "BenchmarkRun"("id") ON DELETE SET NULL ON UPDATE CASCADE;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'CompatibilitySnapshot_gameId_fkey') THEN
    ALTER TABLE "CompatibilitySnapshot" ADD CONSTRAINT "CompatibilitySnapshot_gameId_fkey" FOREIGN KEY ("gameId") REFERENCES "Game"("id") ON DELETE CASCADE ON UPDATE CASCADE;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'CompatibilitySnapshot_gpuId_fkey') THEN
    ALTER TABLE "CompatibilitySnapshot" ADD CONSTRAINT "CompatibilitySnapshot_gpuId_fkey" FOREIGN KEY ("gpuId") REFERENCES "GPU"("id") ON DELETE RESTRICT ON UPDATE CASCADE;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'CompatibilitySnapshot_cpuId_fkey') THEN
    ALTER TABLE "CompatibilitySnapshot" ADD CONSTRAINT "CompatibilitySnapshot_cpuId_fkey" FOREIGN KEY ("cpuId") REFERENCES "CPU"("id") ON DELETE SET NULL ON UPDATE CASCADE;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'CompatibilitySnapshot_generatedFromBenchmarkId_fkey') THEN
    ALTER TABLE "CompatibilitySnapshot" ADD CONSTRAINT "CompatibilitySnapshot_generatedFromBenchmarkId_fkey" FOREIGN KEY ("generatedFromBenchmarkId") REFERENCES "GameGpuBenchmark"("id") ON DELETE SET NULL ON UPDATE CASCADE;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'ScrapeJob_sourceId_fkey') THEN
    ALTER TABLE "ScrapeJob" ADD CONSTRAINT "ScrapeJob_sourceId_fkey" FOREIGN KEY ("sourceId") REFERENCES "BenchmarkSource"("id") ON DELETE SET NULL ON UPDATE CASCADE;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'ScrapeJobLog_scrapeJobId_fkey') THEN
    ALTER TABLE "ScrapeJobLog" ADD CONSTRAINT "ScrapeJobLog_scrapeJobId_fkey" FOREIGN KEY ("scrapeJobId") REFERENCES "ScrapeJob"("id") ON DELETE CASCADE ON UPDATE CASCADE;
  END IF;
END $$;
