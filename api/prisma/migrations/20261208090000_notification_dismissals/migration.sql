-- CreateTable
CREATE TABLE "NotificationDismissal" (
    "id" UUID NOT NULL,
    "userId" UUID NOT NULL,
    "notificationId" TEXT NOT NULL,
    "dismissedAt" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "NotificationDismissal_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "NotificationDismissal_userId_notificationId_key" ON "NotificationDismissal"("userId", "notificationId");

-- CreateIndex
CREATE INDEX "NotificationDismissal_userId_dismissedAt_idx" ON "NotificationDismissal"("userId", "dismissedAt");

-- AddForeignKey
ALTER TABLE "NotificationDismissal" ADD CONSTRAINT "NotificationDismissal_userId_fkey" FOREIGN KEY ("userId") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE;
