import { NotFoundException } from '@nestjs/common';
import { WalletGuard } from './wallet.guard';

describe('WalletGuard', () => {
  const previous = process.env.KYRON_WALLET_ENABLED;
  const guard = new WalletGuard();

  afterEach(() => {
    if (previous === undefined) delete process.env.KYRON_WALLET_ENABLED;
    else process.env.KYRON_WALLET_ENABLED = previous;
  });

  it('denies access unless explicitly enabled', () => {
    delete process.env.KYRON_WALLET_ENABLED;
    expect(() => guard.canActivate()).toThrow(NotFoundException);
    process.env.KYRON_WALLET_ENABLED = 'false';
    expect(() => guard.canActivate()).toThrow(NotFoundException);
    process.env.KYRON_WALLET_ENABLED = 'true';
    expect(guard.canActivate()).toBe(true);
  });
});
