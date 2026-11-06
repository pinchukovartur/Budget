Modal for forms and confirmations of destructive actions.

```jsx
<Dialog title="Удалить платёж?" description="Январь и февраль не изменятся." onClose={close} actions={<><Button variant="secondary">Отмена</Button><Button variant="danger">Удалить</Button></>} />
```

Confirmations always say what will NOT change (history).
