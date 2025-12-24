# PROGRA01 – Aplicación COBOL/CICS de Consulta y Movimientos Bancarios

Transacción CICS pseudoconversacional que permite la consulta, actualización y  
visualización paginada de movimientos bancarios usando pantallas BMS,  
teclas PF y tablas DB2. Utiliza fechas en CICS, CICS LINK para invocar  
el módulo de actualización y CICS XCTL para el control de errores cuando  
los recursos no están disponibles.

---

## 🗄️ Modelo Relacional de la Base de datos

### CLIENTES

- **Columnas:** CUENTA, NOMBRE, DIRECCION, POBLACION, CP, CIUDAD, 
                TELEFONO, SALDO, ULTMOV, VIGENTE  
- **Clave primaria (PK):** CUENTA  
- **Índice único:** CUENTA  
- **Restricciones:** CUENTA NOT NULL  

### MOVIMIENTOS

- **Columnas:** CODIGO, FECHA, CONCEPTO, REFERENCIA, TIPO, IMPORTE, CLIENTE  
- **Clave primaria (PK):** (CODIGO,CLIENTE)
- **Índice único:** (CODIGO,CLIENTE)
- **Índices:** CLIENTE  
- **Clave foránea (FK):** CLIENTE → CLIENTES(CUENTA)  
- **Restricciones:** (CODIGO,CLIENTE) NOT NULL,
                     CLIENTE NOT NULL, restricción de existencia (R.E)  

### Relación entre tablas

- Cada cliente puede tener varios movimientos → Relación 1:N  
- Cada movimiento pertenece a un único cliente  

---

## 🧾 Funcionalidad General

**PROGRA01** permite:

### ✅ 1. Consulta de cuentas

El usuario introduce un número de cuenta y el programa:

- Valida la entrada.  
- Lee la cuenta en la **tabla DB2 CLIENTES**.  
- Si existe, muestra los datos del cliente:
  - Nombre
  - Dirección
  - Población
  - Teléfono
  - Saldo
  - Último movimiento
  - Estado  

**Errores contemplados:**

- Cuenta inexistente  
- Entrada no válida  
- **Tabla DB2 no disponible** (invoca programa `PROERROR`)  
- Fallos de mapa (MAPFAIL)  

---

### 🔄 2. Actualización de cuenta

Con la tecla **PF4**:

- Se llama al programa `MUPDATE` mediante `EXEC CICS LINK`.  
- Se actualizan datos asociados a la cuenta en **DB2**.  
- Se muestra mensaje del resultado.  

---

### 📄 3. Consulta de movimientos bancarios

Con la tecla **PF5**, se habilita un modo de transacción donde:

- Se leen los movimientos desde la **tabla DB2 MOVIMIE**.  
- Se muestran en la pantalla **CLIMAP3**.  
- Se aplica **paginación de 3 movimientos por página** usando:
  - **PF7** – Página anterior  
  - **PF8** – Página siguiente  

Incluye control de:

- Total de registros  
- Página actual  
- Cálculo de última página  
- Navegación segura entre límites  

---

### 🖥️ 4. Gestión de pantallas BMS

El programa utiliza tres pantallas:

- **CLIMAP1** → Entrada de número de cuenta  
- **CLIMAP2** → Información completa del cliente  
- **CLIMAP3** → Listado paginado de movimientos  

Controles adicionales:

- **PF12** → Limpia pantalla  
- **PF3** → Finaliza la transacción  

---

## 📌 Requerimientos técnicos

- Entorno: Mainframe (z/OS CICS/COBOL)  
- Datos CICS:
  - `CLIENTES` (**tabla DB2**)  
  - `MOVIMIE` (**tabla DB2**)  
- Mapas: BMS con mapas de entrada  
- Transacción pseudoconversacional: utiliza COMMAREA  

---

## 🔹 Resumen

Este programa implementa una **aplicación bancaria básica en entorno mainframe**,
permitiendo:

- Consulta de clientes  
- Navegación y visualización de movimientos  
- Actualización de datos  
- Manejo completo de pantallas y teclas PF  
- Integración con otros módulos CICS  

---

## 📂 Archivos relacionados

- `PROGRA01.cbl` – Programa principal  
- `CLIMAP` – Mapa BMS  
- `MUPDATE` – Programa de actualización de cuentas  
- `PROERROR` – Manejo de errores CICS

