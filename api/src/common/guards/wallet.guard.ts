import { CanActivate, Injectable, NotFoundException } from '@nestjs/common';

// Only user-facing endpoints. Keep reconciliation, refunds and provider
// webhooks available even when the client wallet is withdrawn.
export function walletEnabled(): boolean {
  return process.env.KYRON_WALLET_ENABLED === 'true';
}

@Injectable()
export class WalletGuard implements CanActivate {
  canActivate(): boolean {
    if (!walletEnabled()) throw new NotFoundException();
    return true;
  }
}
