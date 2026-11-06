2–4 mutually exclusive options: expense/income, period, view mode.

```jsx
<SegmentedControl options={[{value:'exp',label:'Расход'},{value:'inc',label:'Доход'}]} value={t} onChange={setT} />
```
