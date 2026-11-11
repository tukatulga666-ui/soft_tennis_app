ALTER TABLE "Match"
ADD COLUMN "version" INTEGER NOT NULL DEFAULT 0;

CREATE TABLE "OfflineScoreConflict" (
    "id" TEXT NOT NULL,
    "matchId" TEXT NOT NULL,
    "scorerId" TEXT NOT NULL,
    "deviceId" TEXT NOT NULL,
    "baseVersion" INTEGER NOT NULL,
    "originalOfflineResult" JSONB NOT NULL,
    "originalServerResult" JSONB NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "resolvedAt" TIMESTAMP(3),
    "adminId" TEXT,
    "selectedResult" JSONB,
    "explanation" TEXT,

    CONSTRAINT "OfflineScoreConflict_pkey" PRIMARY KEY ("id"),
    CONSTRAINT "OfflineScoreConflict_matchId_fkey" FOREIGN KEY ("matchId") REFERENCES "Match"("id") ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT "OfflineScoreConflict_scorerId_fkey" FOREIGN KEY ("scorerId") REFERENCES "User"("id") ON DELETE RESTRICT ON UPDATE CASCADE
);

CREATE UNIQUE INDEX "OfflineScoreConflict_one_pending_per_match"
ON "OfflineScoreConflict"("matchId")
WHERE "resolvedAt" IS NULL;

CREATE INDEX "OfflineScoreConflict_matchId_createdAt_idx"
ON "OfflineScoreConflict"("matchId", "createdAt");

CREATE TABLE "OfflineSyncReceipt" (
    "id" TEXT NOT NULL,
    "matchId" TEXT NOT NULL,
    "userId" TEXT NOT NULL,
    "requestId" TEXT NOT NULL,
    "response" JSONB NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "OfflineSyncReceipt_pkey" PRIMARY KEY ("id"),
    CONSTRAINT "OfflineSyncReceipt_userId_requestId_key" UNIQUE ("userId", "requestId"),
    CONSTRAINT "OfflineSyncReceipt_userId_fkey" FOREIGN KEY ("userId") REFERENCES "User"("id") ON DELETE RESTRICT ON UPDATE CASCADE
);

CREATE INDEX "OfflineSyncReceipt_matchId_createdAt_idx"
ON "OfflineSyncReceipt"("matchId", "createdAt");

CREATE TABLE "OfflineScoreAudit" (
    "id" TEXT NOT NULL,
    "matchId" TEXT NOT NULL,
    "conflictId" TEXT NOT NULL,
    "originalOfflineResult" JSONB NOT NULL,
    "originalServerResult" JSONB NOT NULL,
    "adminSelectedAuthoritativeResult" JSONB NOT NULL,
    "adminId" TEXT NOT NULL,
    "decisionDateTime" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "mandatoryExplanation" TEXT NOT NULL,

    CONSTRAINT "OfflineScoreAudit_pkey" PRIMARY KEY ("id"),
    CONSTRAINT "OfflineScoreAudit_conflictId_key" UNIQUE ("conflictId"),
    CONSTRAINT "OfflineScoreAudit_matchId_fkey" FOREIGN KEY ("matchId") REFERENCES "Match"("id") ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT "OfflineScoreAudit_conflictId_fkey" FOREIGN KEY ("conflictId") REFERENCES "OfflineScoreConflict"("id") ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT "OfflineScoreAudit_adminId_fkey" FOREIGN KEY ("adminId") REFERENCES "User"("id") ON DELETE RESTRICT ON UPDATE CASCADE
);

CREATE INDEX "OfflineScoreAudit_matchId_decisionDateTime_idx"
ON "OfflineScoreAudit"("matchId", "decisionDateTime");

CREATE TABLE "ScorerLease" (
    "matchId" TEXT NOT NULL,
    "userId" TEXT NOT NULL,
    "deviceId" TEXT,
    "claimedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "ScorerLease_pkey" PRIMARY KEY ("matchId"),
    CONSTRAINT "ScorerLease_matchId_fkey" FOREIGN KEY ("matchId") REFERENCES "Match"("id") ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT "ScorerLease_userId_fkey" FOREIGN KEY ("userId") REFERENCES "User"("id") ON DELETE RESTRICT ON UPDATE CASCADE
);

CREATE TABLE "ScorerTakeoverAudit" (
    "id" TEXT NOT NULL,
    "matchId" TEXT NOT NULL,
    "previousScorerId" TEXT,
    "previousDeviceId" TEXT,
    "newScorerId" TEXT NOT NULL,
    "adminId" TEXT NOT NULL,
    "occurredAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "explanation" TEXT NOT NULL,

    CONSTRAINT "ScorerTakeoverAudit_pkey" PRIMARY KEY ("id"),
    CONSTRAINT "ScorerTakeoverAudit_matchId_fkey" FOREIGN KEY ("matchId") REFERENCES "Match"("id") ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT "ScorerTakeoverAudit_previousScorerId_fkey" FOREIGN KEY ("previousScorerId") REFERENCES "User"("id") ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT "ScorerTakeoverAudit_newScorerId_fkey" FOREIGN KEY ("newScorerId") REFERENCES "User"("id") ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT "ScorerTakeoverAudit_adminId_fkey" FOREIGN KEY ("adminId") REFERENCES "User"("id") ON DELETE RESTRICT ON UPDATE CASCADE
);

CREATE INDEX "ScorerTakeoverAudit_matchId_occurredAt_idx"
ON "ScorerTakeoverAudit"("matchId", "occurredAt");

CREATE FUNCTION prevent_offline_score_audit_mutation()
RETURNS trigger AS $$
BEGIN
    RAISE EXCEPTION 'OfflineScoreAudit records are immutable';
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER "OfflineScoreAudit_immutable"
BEFORE UPDATE OR DELETE ON "OfflineScoreAudit"
FOR EACH ROW EXECUTE FUNCTION prevent_offline_score_audit_mutation();

CREATE TRIGGER "OfflineScoreAudit_no_truncate"
BEFORE TRUNCATE ON "OfflineScoreAudit"
FOR EACH STATEMENT EXECUTE FUNCTION prevent_offline_score_audit_mutation();
