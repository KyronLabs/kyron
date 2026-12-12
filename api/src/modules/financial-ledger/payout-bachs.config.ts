/**
 * Bachs corridor configuration that both the withdrawal service and the
 * provider implementations need. These helpers live in a leaf module so the
 * withdrawal service can read the corridor currency without importing the
 * provider implementations, which themselves import domain types from the
 * withdrawal service.
 */

/** The one currency whose payout corridor the business has opened. */
export function bachsPayoutCurrency(): string {
  const currency = process.env.PAYOUT_BACHS_CURRENCY?.trim() ?? '';
  return /^[A-Z]{3}$/.test(currency) ? currency : 'GHS';
}

/**
 * The currency of the treasury balance that funds payouts. Bachs funds
 * Nigerian bank payouts from an NGN balance, but every international bank and
 * mobile money route is funded from the USD balance, so a GHS corridor payout
 * is always a cross-currency payout that needs a provider quote.
 */
export function bachsBalanceCurrency(): string {
  const currency = process.env.PAYOUT_BACHS_BALANCE_CURRENCY?.trim() ?? '';
  return /^[A-Z]{3}$/.test(currency) ? currency : 'USD';
}
