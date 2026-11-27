# 💎 AdvancedToken — ERC-20 con congelamiento, acuñación y quema

[![Foundry tests](https://github.com/virginiacastellano/AdvancedToken/actions/workflows/test.yml/badge.svg)](https://github.com/virginiacastellano/AdvancedToken/actions/workflows/test.yml)

Token ERC-20 construido sobre **OpenZeppelin v5** con controles administrativos, y probado con **Foundry**.

## ✨ Funcionalidades

| Función | Quién | Qué hace |
|---|---|---|
| `freezeAccount` / `unfreezeAccount` | dueña del contrato | Una cuenta congelada no puede enviar, recibir, quemar ni ser usada con `transferFrom` |
| `mint` | dueña del contrato | Crea tokens nuevos |
| `burn` / `burnFrom` | titular | Destruye tokens (`ERC20Burnable` de OpenZeppelin) |
| `isFrozen` | cualquiera | Consulta si una cuenta está congelada |

## 🧠 Decisiones de diseño

- **Un solo punto de control:** la regla de congelamiento vive en `_update`, la función por la que OpenZeppelin v5 pasa todas las transferencias, acuñaciones y quemas. Así ningún camino puede saltearla.
- **Sin SafeMath:** desde Solidity 0.8 los desbordamientos se controlan de forma nativa (SafeMath se eliminó en OpenZeppelin v5).
- **Errores personalizados** en lugar de mensajes de texto: cuestan menos gas y son fáciles de interpretar.
- **Supuesto de confianza:** la dueña puede acuñar sin límite y congelar cualquier cuenta. Sirve para un token con permisos o de cumplimiento normativo; para un token público, el siguiente paso sería un tope de emisión y pasar la propiedad a una multifirma o a un timelock.

## 🧪 Tests

`test/AdvancedToken.t.sol` cubre el congelamiento (envío, recepción, `transferFrom` y quema), el control de acceso, la acuñación, la quema y transferencias con fuzzing.

```bash
git clone --recursive https://github.com/virginiacastellano/AdvancedToken.git
cd AdvancedToken
forge test -vv
```
