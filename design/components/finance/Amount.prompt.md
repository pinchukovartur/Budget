Formatted money value — the only way to print a sum.

```jsx
<Amount value={1550} currency="BYN" size="lg" />
<Amount value={500} tone="income" />
```

Also exports `formatMoney(value, {cents, sign})` — on the namespace as `FormatMoney`. Income tone auto-adds “+”; negatives use U+2212.
