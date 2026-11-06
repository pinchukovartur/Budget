Amount entry with currency chip and live conversion line. Use size="lg" for quick add.

```jsx
<MoneyInput size="lg" value={v} onChange={setV} currency="USD" baseCurrency="BYN" rate="3,10" />
```

Digits are grouped with narrow spaces as you type. Conversion line appears when currency ≠ baseCurrency and a rate is set.
