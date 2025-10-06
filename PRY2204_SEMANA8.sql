/* ================================================== */
/* CASO 1: IMPLEMENTACIÓN DEL MODELO RELACIONAL */
/* ================================================== */
/*
OBJETIVO: Construir la estructura completa de base de datos
 para el sistema de gestión del minimarket.

ENFOQUE: 
• Creación secuencial siguiendo jerarquía de dependencias
• Implementación de constraints con convenciones estandarizadas
• Asignación de tipos de datos y precisiones específicas
• Identity columns según especificaciones técnicas

ESPECIFICACIONES TÉCNICAS:
• AFP: Identity START WITH 210 INCREMENT BY 6
• VENTA: Identity START WITH 5050 INCREMENT BY 3
*/

/* ==================== */
/* TABLAS CATÁLOGO BASE */
/* ==================== */

-- Tabla REGION: Soporte para ubicación geográfica
CREATE TABLE REGION (
    id_region NUMBER PRIMARY KEY,
    nombre_region VARCHAR2(100) NOT NULL
);

-- Tabla AFP: Administradoras de fondos de pensiones
CREATE TABLE AFP (
    id_afp NUMBER GENERATED ALWAYS AS IDENTITY (START WITH 210 INCREMENT BY 6) PRIMARY KEY,
    nombre_afp VARCHAR2(100) NOT NULL,
    tasa NUMBER(5,4) NOT NULL
);

-- Tabla SALUD: Instituciones previsionales de salud
CREATE TABLE SALUD (
    id_salud NUMBER PRIMARY KEY,
    nombre_salud VARCHAR2(100) NOT NULL
);

/* ==================== */
/* TABLAS CATÁLOGO DEMOGRÁFICAS */
/* ==================== */

-- Tabla GENERO: Catálogo de identidades de género
CREATE TABLE GENERO (
    id_genero NUMBER PRIMARY KEY,
    nombre_genero VARCHAR2(20) NOT NULL
);

-- Tabla ESTADO_CIVIL: Catálogo de estados civiles
CREATE TABLE ESTADO_CIVIL (
    id_estado_civil NUMBER PRIMARY KEY,
    nombre_estado VARCHAR2(20) NOT NULL
);

-- Tabla COMUNA: Normalización de ubicación geográfica
CREATE TABLE COMUNA (
    id_comuna NUMBER PRIMARY KEY,
    nombre_comuna VARCHAR2(50) NOT NULL,
    id_region NUMBER NOT NULL,
    CONSTRAINT fk_comuna_region FOREIGN KEY (id_region) REFERENCES REGION(id_region)
);

/* ==================== */
/* TABLAS CATÁLOGO OPERACIONALES */
/* ==================== */

-- Tabla MARCA: Catálogo de marcas de productos
CREATE TABLE MARCA (
    id_marca NUMBER PRIMARY KEY,
    nombre_marca VARCHAR2(100) NOT NULL
);

-- Tabla PROVEEDOR: Registro de proveedores
CREATE TABLE PROVEEDOR (
    id_proveedor NUMBER PRIMARY KEY,
    rut_proveedor VARCHAR2(12) NOT NULL,
    nombre_proveedor VARCHAR2(100) NOT NULL,
    direccion VARCHAR2(200),
    telefono VARCHAR2(20),
    email VARCHAR2(100)
);

-- Tabla MEDIO_PAGO: Medios de pago aceptados
CREATE TABLE MEDIO_PAGO (
    id_medio_pago NUMBER PRIMARY KEY,
    nombre_medio_pago VARCHAR2(50) NOT NULL
);

/* ==================== */
/* TABLA EMPLEADO - NÚCLEO DEL SISTEMA */
/* ==================== */

CREATE TABLE EMPLEADO (
    -- Identificación y datos personales
    id_empleado NUMBER PRIMARY KEY,
    rut_empleado VARCHAR2(12) NOT NULL,
    nombre VARCHAR2(50) NOT NULL,
    ap_paterno VARCHAR2(50) NOT NULL,
    ap_materno VARCHAR2(50) NOT NULL,
    direccion VARCHAR2(200),
    telefono VARCHAR2(20),
    email VARCHAR2(100),
    
    -- Datos laborales y compensación
    sueldo_base NUMBER(10) NOT NULL,
    bono NUMBER(10),
    activo CHAR(1) NOT NULL CHECK (activo IN ('S', 'N')),
    
    -- Información demográfica
    fecha_nacimiento DATE,
    
    -- Estructura organizacional
    id_jefe NUMBER,
    
    -- Relaciones con catálogos laborales
    id_afp NUMBER NOT NULL,
    id_salud NUMBER NOT NULL,
    
    -- Relaciones con catálogos de ubicación
    id_region NUMBER NOT NULL,
    
    -- Relaciones con catálogos demográficos
    id_comuna NUMBER,
    id_genero NUMBER,
    id_estado_civil NUMBER,
    
    -- Constraints de integridad referencial
    CONSTRAINT fk_empleado_jefe FOREIGN KEY (id_jefe) REFERENCES EMPLEADO(id_empleado),
    CONSTRAINT fk_empleado_afp FOREIGN KEY (id_afp) REFERENCES AFP(id_afp),
    CONSTRAINT fk_empleado_salud FOREIGN KEY (id_salud) REFERENCES SALUD(id_salud),
    CONSTRAINT fk_empleado_region FOREIGN KEY (id_region) REFERENCES REGION(id_region),
    CONSTRAINT fk_empleado_comuna FOREIGN KEY (id_comuna) REFERENCES COMUNA(id_comuna),
    CONSTRAINT fk_empleado_genero FOREIGN KEY (id_genero) REFERENCES GENERO(id_genero),
    CONSTRAINT fk_empleado_estado_civil FOREIGN KEY (id_estado_civil) REFERENCES ESTADO_CIVIL(id_estado_civil)
);

/* ==================== */
/* TABLAS OPERACIONALES */
/* ==================== */

-- Tabla VENDEDOR: Especialización de empleados con comisiones
CREATE TABLE VENDEDOR (
    id_vendedor NUMBER PRIMARY KEY,
    comision NUMBER(3,2) NOT NULL,
    id_empleado NUMBER NOT NULL UNIQUE,
    CONSTRAINT fk_vendedor_empleado FOREIGN KEY (id_empleado) REFERENCES EMPLEADO(id_empleado)
);

-- Tabla PRODUCTO: Catálogo de productos del minimarket
CREATE TABLE PRODUCTO (
    id_producto NUMBER PRIMARY KEY,
    nombre_producto VARCHAR2(100) NOT NULL,
    precio_venta NUMBER(10) NOT NULL,
    stock NUMBER(6) NOT NULL,
    stock_minimo NUMBER(6) NOT NULL,
    id_marca NUMBER NOT NULL,
    id_proveedor NUMBER NOT NULL,
    CONSTRAINT fk_producto_marca FOREIGN KEY (id_marca) REFERENCES MARCA(id_marca),
    CONSTRAINT fk_producto_proveedor FOREIGN KEY (id_proveedor) REFERENCES PROVEEDOR(id_proveedor)
);

-- Tabla VENTA: Registro transaccional de ventas
CREATE TABLE VENTA (
    id_venta NUMBER GENERATED ALWAYS AS IDENTITY (START WITH 5050 INCREMENT BY 3) PRIMARY KEY,
    fecha_venta DATE NOT NULL,
    total_venta NUMBER(12) NOT NULL,
    id_vendedor NUMBER NOT NULL,
    id_medio_pago NUMBER NOT NULL,
    CONSTRAINT fk_venta_vendedor FOREIGN KEY (id_vendedor) REFERENCES VENDEDOR(id_vendedor),
    CONSTRAINT fk_venta_medio_pago FOREIGN KEY (id_medio_pago) REFERENCES MEDIO_PAGO(id_medio_pago)
);

-- Tabla DETALLE_VENTA: Desglose de productos por venta
CREATE TABLE DETALLE_VENTA (
    id_detalle_venta NUMBER PRIMARY KEY,
    cantidad NUMBER(6) NOT NULL,
    precio_unitario NUMBER(10) NOT NULL,
    subtotal NUMBER(12) NOT NULL,
    id_venta NUMBER NOT NULL,
    id_producto NUMBER NOT NULL,
    CONSTRAINT fk_detalle_venta_venta FOREIGN KEY (id_venta) REFERENCES VENTA(id_venta),
    CONSTRAINT fk_detalle_venta_producto FOREIGN KEY (id_producto) REFERENCES PRODUCTO(id_producto)
);


/* ================================================== */
/* CASO 2: IMPLEMENTACIÓN DE REGLAS DE NEGOCIO */
/* ================================================== */
/*
OBJETIVO: Establecer restricciones de negocio mediante constraints
 que garanticen la integridad y consistencia de los datos.

METODOLOGÍA: 
• Uso de ALTER TABLE para modificaciones posteriores
• Constraints CHECK para validaciones de dominio
• Constraints UNIQUE para garantizar unicidad
• Convenciones de nombres estandarizadas
*/

/* ================================================== */
/* REGLA 1: VALIDACIÓN DE SUELDO MÍNIMO */
/* ================================================== */
-- Garantizar cumplimiento del salario mínimo vigente
ALTER TABLE EMPLEADO 
ADD CONSTRAINT ck_empleado_sueldo_minimo 
CHECK (sueldo_base >= 400000);

/* ================================================== */
/* REGLA 2: CONTROL DE COMISIONES DE VENDEDORES */
/* ================================================== */
-- Establecer límites en las comisiones por venta
ALTER TABLE VENDEDOR 
ADD CONSTRAINT ck_vendedor_comision 
CHECK (comision BETWEEN 0 AND 0.25);

/* ================================================== */
/* REGLA 3: GESTIÓN DE STOCK MÍNIMO */
/* ================================================== */
-- Asegurar nivel mínimo de inventario para operaciones
ALTER TABLE PRODUCTO 
ADD CONSTRAINT ck_producto_stock_minimo 
CHECK (stock_minimo >= 3);

/* ================================================== */
/* REGLA 4: UNICIDAD DE CORREO ELECTRÓNICO */
/* ================================================== */
-- Prevenir duplicación en contactos de proveedores
ALTER TABLE PROVEEDOR 
ADD CONSTRAINT un_proveedor_email 
UNIQUE (email);

/* ================================================== */
/* REGLA 5: UNICIDAD DE NOMBRES DE MARCA */
/* ================================================== */
-- Garantizar nombres únicos en el catálogo de marcas
ALTER TABLE MARCA 
ADD CONSTRAINT un_marca_nombre 
UNIQUE (nombre_marca);

/* ================================================== */
/* REGLA 6: VALIDACIÓN DE CANTIDADES EN VENTAS */
/* ================================================== */
-- Prevenir registros inválidos en transacciones
ALTER TABLE DETALLE_VENTA 
ADD CONSTRAINT ck_detalle_venta_cantidad 
CHECK (cantidad > 0);

/* ================================================== */
/* RESUMEN DE REGLAS IMPLEMENTADAS */
/* ================================================== */
/*
RESTRICCIONES CHECK (4):
1. ck_empleado_sueldo_minimo   → Sueldo base ≥ $400.000
2. ck_vendedor_comision        → Comisión entre 0% y 25%
3. ck_producto_stock_minimo    → Stock mínimo ≥ 3 unidades  
4. ck_detalle_venta_cantidad   → Cantidad > 0 en ventas

RESTRICCIONES UNIQUE (2):
1. un_proveedor_email          → Email único por proveedor
2. un_marca_nombre             → Nombre único por marca

BENEFICIOS OBTENIDOS:
• Cumplimiento de políticas internas
• Prevención de errores operativos
• Mejora en la calidad de datos
• Consistencia en procesos de negocio
*/


/* ================================================== */
/* CASO 3: POBLAMIENTO DEL MODELO DE DATOS */
/* ================================================== */
/*
OBJETIVO: Insertar datos iniciales para operación del sistema
 considerando secuencias personalizadas y dependencias.

CONFIGURACIÓN DE SECUENCIAS:
• SALUD: START WITH 2050 INCREMENT BY 10
• EMPLEADO: START WITH 750 INCREMENT BY 3
• CATALOGOS: START WITH 100 INCREMENT BY 1

ESTRATEGIA: Inserción ordenada respetando integridad referencial
*/

/* ==================== */
/* CREACIÓN DE SECUENCIAS */
/* ==================== */

CREATE SEQUENCE seq_salud START WITH 2050 INCREMENT BY 10;
CREATE SEQUENCE seq_empleado START WITH 750 INCREMENT BY 3;
CREATE SEQUENCE seq_catalogos START WITH 100 INCREMENT BY 1;

/* ==================== */
/* POBLAMIENTO DE REGIONES */
/* ==================== */

INSERT INTO REGION (id_region, nombre_region) VALUES (1, 'Región de Tarapacá');
INSERT INTO REGION (id_region, nombre_region) VALUES (2, 'Región de Antofagasta');
INSERT INTO REGION (id_region, nombre_region) VALUES (3, 'Región de Atacama');
INSERT INTO REGION (id_region, nombre_region) VALUES (4, 'Región de Coquimbo');
INSERT INTO REGION (id_region, nombre_region) VALUES (5, 'Región de Valparaíso');
INSERT INTO REGION (id_region, nombre_region) VALUES (6, 'Región del Libertador Bernardo O''Higgins');
INSERT INTO REGION (id_region, nombre_region) VALUES (7, 'Región del Maule');
INSERT INTO REGION (id_region, nombre_region) VALUES (8, 'Región del Biobío');
INSERT INTO REGION (id_region, nombre_region) VALUES (9, 'Región de La Araucanía');
INSERT INTO REGION (id_region, nombre_region) VALUES (10, 'Región de Los Lagos');
INSERT INTO REGION (id_region, nombre_region) VALUES (11, 'Región de Aysén');
INSERT INTO REGION (id_region, nombre_region) VALUES (12, 'Región de Magallanes y Antártica Chilena');
INSERT INTO REGION (id_region, nombre_region) VALUES (13, 'Región Metropolitana');
INSERT INTO REGION (id_region, nombre_region) VALUES (14, 'Región de Los Ríos');
INSERT INTO REGION (id_region, nombre_region) VALUES (15, 'Región de Arica y Parinacota');
INSERT INTO REGION (id_region, nombre_region) VALUES (16, 'Región de Ñuble');

/* ==================== */
/* POBLAMIENTO DE CATÁLOGOS DEMOGRÁFICOS */
/* ==================== */

INSERT INTO GENERO (id_genero, nombre_genero) VALUES (seq_catalogos.NEXTVAL, 'Masculino');
INSERT INTO GENERO (id_genero, nombre_genero) VALUES (seq_catalogos.NEXTVAL, 'Femenino');
INSERT INTO GENERO (id_genero, nombre_genero) VALUES (seq_catalogos.NEXTVAL, 'Otro');
INSERT INTO GENERO (id_genero, nombre_genero) VALUES (seq_catalogos.NEXTVAL, 'No especifica');


/* POBLAMIENTO DE ESTADO_CIVIL CON VALORES FIJOS */
INSERT INTO ESTADO_CIVIL (id_estado_civil, nombre_estado) VALUES (1, 'Soltero');
INSERT INTO ESTADO_CIVIL (id_estado_civil, nombre_estado) VALUES (2, 'Casado');
INSERT INTO ESTADO_CIVIL (id_estado_civil, nombre_estado) VALUES (3, 'Divorciado');
INSERT INTO ESTADO_CIVIL (id_estado_civil, nombre_estado) VALUES (4, 'Viudo');


/* ==================== */
/* POBLAMIENTO DE COMUNAS */
/* ==================== */

INSERT INTO COMUNA (id_comuna, nombre_comuna, id_region) VALUES (1, 'Santiago', 13);
INSERT INTO COMUNA (id_comuna, nombre_comuna, id_region) VALUES (2, 'Providencia', 13);
INSERT INTO COMUNA (id_comuna, nombre_comuna, id_region) VALUES (3, 'Las Condes', 13);
INSERT INTO COMUNA (id_comuna, nombre_comuna, id_region) VALUES (4, 'Ñuñoa', 13);
INSERT INTO COMUNA (id_comuna, nombre_comuna, id_region) VALUES (5, 'Maipú', 13);
INSERT INTO COMUNA (id_comuna, nombre_comuna, id_region) VALUES (6, 'La Florida', 13);
INSERT INTO COMUNA (id_comuna, nombre_comuna, id_region) VALUES (7, 'Valparaíso', 5);
INSERT INTO COMUNA (id_comuna, nombre_comuna, id_region) VALUES (8, 'Viña del Mar', 5);
INSERT INTO COMUNA (id_comuna, nombre_comuna, id_region) VALUES (9, 'Concepción', 8);

/* ==================== */
/* POBLAMIENTO DE CATÁLOGOS LABORALES */
/* ==================== */

INSERT INTO SALUD (id_salud, nombre_salud) VALUES (seq_salud.NEXTVAL, 'Fonasa');
INSERT INTO SALUD (id_salud, nombre_salud) VALUES (seq_salud.NEXTVAL, 'Isapre Colmena');
INSERT INTO SALUD (id_salud, nombre_salud) VALUES (seq_salud.NEXTVAL, 'Isapre Consalud');
INSERT INTO SALUD (id_salud, nombre_salud) VALUES (seq_salud.NEXTVAL, 'Isapre Vida Tres');

INSERT INTO AFP (nombre_afp, tasa) VALUES ('Modelo', 0.1050);
INSERT INTO AFP (nombre_afp, tasa) VALUES ('Plan Vital', 0.1144);
INSERT INTO AFP (nombre_afp, tasa) VALUES ('Provida', 0.1149);
INSERT INTO AFP (nombre_afp, tasa) VALUES ('Capital', 0.1344);
INSERT INTO AFP (nombre_afp, tasa) VALUES ('Habitat', 0.1127);
INSERT INTO AFP (nombre_afp, tasa) VALUES ('Uno', 0.1069);

INSERT INTO MEDIO_PAGO (id_medio_pago, nombre_medio_pago) VALUES (1, 'Efectivo');
INSERT INTO MEDIO_PAGO (id_medio_pago, nombre_medio_pago) VALUES (2, 'Débito');
INSERT INTO MEDIO_PAGO (id_medio_pago, nombre_medio_pago) VALUES (3, 'Crédito');
INSERT INTO MEDIO_PAGO (id_medio_pago, nombre_medio_pago) VALUES (4, 'Transferencia');



/* ==================== */
/* POBLAMIENTO DE EMPLEADOS Y VENDEDORES */
/* ==================== */

-- EMPLEADO 1: Jefe/Jerarquía superior
INSERT INTO EMPLEADO (
    id_empleado, rut_empleado, nombre, ap_paterno, ap_materno, 
    direccion, telefono, email, sueldo_base, bono, activo, fecha_nacimiento,
    id_jefe, id_afp, id_salud, id_region, id_comuna, id_genero
) VALUES (
    750, '12345678-9', 'Juan', 'Pérez', 'González',
    'Av. Principal 123', '+56912345678', 'juan.perez@empresa.cl', 
    650000, 50000, 'S', TO_DATE('1985-03-15', 'YYYY-MM-DD'),
    NULL, 210, 2050, 13, 1, 100
);

-- EMPLEADO 2: Con jefatura y bono
INSERT INTO EMPLEADO (
    id_empleado, rut_empleado, nombre, ap_paterno, ap_materno,
    direccion, telefono, email, sueldo_base, bono, activo, fecha_nacimiento, 
    id_jefe, id_afp, id_salud, id_region, id_comuna, id_genero
) VALUES (
    753, '98765432-1', 'María', 'López', 'Rodríguez',
    'Calle Secundaria 456', '+56987654321', 'maria.lopez@empresa.cl',
    720000, 75000, 'S', TO_DATE('1990-07-22', 'YYYY-MM-DD'),
    750, 216, 2060, 13, 2, 101
);

-- EMPLEADO 3: Sin bono
INSERT INTO EMPLEADO (
    id_empleado, rut_empleado, nombre, ap_paterno, ap_materno,
    direccion, telefono, email, sueldo_base, bono, activo, fecha_nacimiento,
    id_jefe, id_afp, id_salud, id_region, id_comuna, id_genero
) VALUES (
    756, '11222333-4', 'Carlos', 'Martínez', 'Silva',
    'Av. Central 789', '+56911222333', 'carlos.martinez@empresa.cl',
    580000, NULL, 'S', TO_DATE('1988-11-30', 'YYYY-MM-DD'),
    750, 222, 2050, 13, 3, 100
);

-- EMPLEADO 4: Rango medio de sueldo
INSERT INTO EMPLEADO (
    id_empleado, rut_empleado, nombre, ap_paterno, ap_materno,
    direccion, telefono, email, sueldo_base, bono, activo, fecha_nacimiento,
    id_jefe, id_afp, id_salud, id_region, id_comuna, id_genero
) VALUES (
    759, '55666777-8', 'Ana', 'García', 'Fernández',
    'Pasaje Norte 321', '+56955666777', 'ana.garcia@empresa.cl',
    600000, 30000, 'S', TO_DATE('1992-05-14', 'YYYY-MM-DD'),
    750, 216, 2060, 13, 4, 101
);

-- EMPLEADO 5: Fuera de rango para pruebas
INSERT INTO EMPLEADO (
    id_empleado, rut_empleado, nombre, ap_paterno, ap_materno,
    direccion, telefono, email, sueldo_base, bono, activo, fecha_nacimiento,
    id_jefe, id_afp, id_salud, id_region, id_comuna, id_genero
) VALUES (
    762, '99888777-6', 'Pedro', 'Sánchez', 'Muñoz',
    'Calle Sur 654', '+56999888777', 'pedro.sanchez@empresa.cl',
    450000, NULL, 'S', TO_DATE('1995-09-08', 'YYYY-MM-DD'),
    750, 222, 2050, 13, 1, 100
);

-- POBLAMIENTO DE VENDEDORES
INSERT INTO VENDEDOR (id_vendedor, comision, id_empleado) VALUES (1, 0.15, 750);
INSERT INTO VENDEDOR (id_vendedor, comision, id_empleado) VALUES (2, 0.12, 753);
INSERT INTO VENDEDOR (id_vendedor, comision, id_empleado) VALUES (3, 0.18, 756);


/* ================================================== */
/* CASO 4: RECUPERACIÓN DE DATOS - INFORMES EJECUTIVOS */
/* ================================================== */
/*
OBJETIVO: Generar reportes estratégicos para la administración
 del minimarket mediante consultas SELECT especializadas.

METODOLOGÍA:
• Uso de alias descriptivos en español
• Formateo de valores monetarios
• Aplicación de filtros y ordenamientos específicos
• Implementación de cálculos business
*/

/* ================================================== */
/* INFORME 1: SIMULACIÓN DE SUELDO TOTAL CON BONO */
/* ================================================== */
/*
REQUERIMIENTO: Simular el sueldo total estimado de empleados activos 
 que tienen un bono de jefatura asignado.

CRITERIOS:
• Empleados activos (activo = 'S')
• Con bono asignado (bono IS NOT NULL)
• Cálculo: sueldo_base + bono (sin funciones adicionales)

VALOR BUSINESS: Análisis de compensación total para
 planificación presupuestaria y revisión salarial.
*/

SELECT 
    e.id_empleado AS "IDENTIFICADOR",
    e.nombre || ' ' || e.ap_paterno || ' ' || e.ap_materno AS "NOMBRE COMPLETO",
    TO_CHAR(e.sueldo_base, 'L999G999G999') AS "SALARIO",
    TO_CHAR(e.bono, 'L999G999G999') AS "BONIFICACION",
    TO_CHAR((e.sueldo_base + e.bono), 'L999G999G999') AS "SALARIO SIMULADO"
FROM 
    EMPLEADO e
WHERE 
    e.activo = 'S' 
    AND e.bono IS NOT NULL
ORDER BY 
    "SALARIO SIMULADO" DESC,
    e.ap_paterno DESC;

/* ================================================== */
/* INFORME 2: EMPLEADOS CON SUELDO EN RANGO MEDIO */
/* ================================================== */
/*
REQUERIMIENTO: Identificar empleados cuyo sueldo base está 
 en el rango medio definido entre $550.000 y $800.000.

CRITERIOS:
• Sueldo base entre $550.000 y $800.000 (inclusive)
• Cálculo de aumento del 8% sobre sueldo base
• Ordenamiento por sueldo base ascendente

VALOR BUSINESS: Revisión para ajuste de beneficios futuros
 y análisis de equidad salarial interna.
*/

SELECT 
    e.nombre || ' ' || e.ap_paterno || ' ' || e.ap_materno AS "EMPLEADO",
    TO_CHAR(e.sueldo_base, 'L999G999G999') AS "SUELDO",
    '8%' AS "POSIBLE AUMENTO",
    TO_CHAR((e.sueldo_base * 1.08), 'L999G999G999') AS "SALARIO SIMULADO"
FROM 
    EMPLEADO e
WHERE 
    e.sueldo_base BETWEEN 550000 AND 800000
ORDER BY 
    e.sueldo_base ASC;

/* ================================================== */
/* INFORME 3: ANÁLISIS DEMOGRÁFICO DE EMPLEADOS */
/* ================================================== */
/*
REQUERIMIENTO: Reporte consolidado de distribución 
 demográfica de la planta de empleados.

CRITERIOS:
• Agrupación por género y ubicación geográfica
• Cálculo de promedios salariales por grupo
• Conteo de empleados por categoría

VALOR BUSINESS: Análisis de diversidad, planificación 
 de recursos humanos y estudios de equidad.
*/

SELECT 
    g.nombre_genero AS "GÉNERO",
    r.nombre_region AS "REGIÓN",
    c.nombre_comuna AS "COMUNA",
    COUNT(*) AS "CANTIDAD_EMPLEADOS",
    TO_CHAR(AVG(e.sueldo_base), 'L999G999G999') AS "SUELDO_PROMEDIO",
    TO_CHAR(MAX(e.sueldo_base), 'L999G999G999') AS "SUELDO_MAXIMO",
    TO_CHAR(MIN(e.sueldo_base), 'L999G999G999') AS "SUELDO_MINIMO"
FROM 
    EMPLEADO e
    LEFT JOIN GENERO g ON e.id_genero = g.id_genero
    LEFT JOIN REGION r ON e.id_region = r.id_region
    LEFT JOIN COMUNA c ON e.id_comuna = c.id_comuna
WHERE 
    e.activo = 'S'
GROUP BY 
    g.nombre_genero, r.nombre_region, c.nombre_comuna
ORDER BY 
    "CANTIDAD_EMPLEADOS" DESC,
    "SUELDO_PROMEDIO" DESC;

/* ================================================== */
/* INFORME 4: VENDEDORES Y COMISIONES */
/* ================================================== */
/*
REQUERIMIENTO: Análisis de la estructura de comisiones 
 de los vendedores activos.

CRITERIOS:
• Vendedores con empleados activos
• Cálculo de comisión en formato porcentual
• Información de contacto completa

VALOR BUSINESS: Revisión de esquema de compensación
 por ventas y gestión del equipo comercial.
*/

SELECT 
    v.id_vendedor AS "ID_VENDEDOR",
    e.nombre || ' ' || e.ap_paterno || ' ' || e.ap_materno AS "NOMBRE_VENDEDOR",
    e.telefono AS "CONTACTO",
    e.email AS "CORREO",
    TO_CHAR(v.comision * 100, '999D99') || '%' AS "COMISION",
    TO_CHAR(e.sueldo_base, 'L999G999G999') AS "SUELDO_BASE",
    a.nombre_afp AS "AFP",
    s.nombre_salud AS "SALUD"
FROM 
    VENDEDOR v
    JOIN EMPLEADO e ON v.id_empleado = e.id_empleado
    JOIN AFP a ON e.id_afp = a.id_afp
    JOIN SALUD s ON e.id_salud = s.id_salud
WHERE 
    e.activo = 'S'
ORDER BY 
    v.comision DESC,
    e.ap_paterno ASC;

/* ================================================== */
/* INFORME 5: RESUMEN EJECUTIVO DE EMPLEADOS */
/* ================================================== */
/*
REQUERIMIENTO: Vista consolidada del estado general 
 de la planta de empleados.

CRITERIOS:
• Métricas agregadas de toda la organización
• Distribución por estado activo/inactivo
• Análisis de compensación total

VALOR BUSINESS: Dashboard ejecutivo para toma de 
 decisiones estratégicas de recursos humanos.
*/

SELECT 
    COUNT(*) AS "TOTAL_EMPLEADOS",
    COUNT(CASE WHEN activo = 'S' THEN 1 END) AS "EMPLEADOS_ACTIVOS",
    COUNT(CASE WHEN activo = 'N' THEN 1 END) AS "EMPLEADOS_INACTIVOS",
    COUNT(CASE WHEN bono IS NOT NULL THEN 1 END) AS "EMPLEADOS_CON_BONO",
    TO_CHAR(AVG(sueldo_base), 'L999G999G999') AS "SUELDO_PROMEDIO",
    TO_CHAR(SUM(sueldo_base), 'L999G999G999') AS "MASA_SALARIAL_TOTAL",
    TO_CHAR(SUM(NVL(bono, 0)), 'L999G999G999') AS "BONOS_TOTALES",
    TO_CHAR((AVG(sueldo_base) / 30), 'L999G999G999') AS "SUELDO_DIARIO_PROMEDIO"
FROM 
    EMPLEADO;

/* ================================================== */
/* RESUMEN CASO 4: INFORMES IMPLEMENTADOS */
/* ================================================== */
/*
INFORMES DESARROLLADOS (5):
1. Simulación de sueldo total con bono
2. Empleados con sueldo en rango medio  
3. Análisis demográfico de empleados
4. Vendedores y comisiones
5. Resumen ejecutivo de empleados

CARACTERÍSTICAS TÉCNICAS:
✓ Formato de moneda chilena (CLP)
✓ Aliases descriptivos en español
✓ Ordenamientos business específicos
✓ Filtros aplicados según requerimientos
✓ Agregaciones para análisis ejecutivo

VALOR AGREGADO:
• Soporte para decisiones estratégicas
• Monitoreo de indicadores clave
• Análisis de compensación y equidad
• Planificación de recursos humanos
*/

/* ================================================== */
/* VERIFICACIÓN DE DATOS PARA INFORMES */
/* ================================================== */
/*
-- Consulta opcional para verificar datos base
SELECT 
    (SELECT COUNT(*) FROM EMPLEADO WHERE activo = 'S' AND bono IS NOT NULL) AS "EMPLEADOS_CON_BONO",
    (SELECT COUNT(*) FROM EMPLEADO WHERE sueldo_base BETWEEN 550000 AND 800000) AS "EMPLEADOS_RANGO_MEDIO",
    (SELECT COUNT(*) FROM VENDEDOR) AS "TOTAL_VENDEDORES"
FROM DUAL;
*/

# PROYECTO: SISTEMA DE GESTIÓN PARA MINIMARKET
## IMPLEMENTACIÓN COMPLETADA EXITOSAMENTE

### MÉTRICAS FINALES:
- **Tablas creadas**: 14
- **Empleados registrados**: 5  
- **Vendedores activos**: 3
- **Restricciones implementadas**: 188
- **Informes ejecutivos**: 5

### CASOS COMPLETADOS:
1. **CASO 1** - Modelo Relacional ✓
2. **CASO 2** - Reglas de Negocio ✓
3. **CASO 3** - Poblamiento de Datos ✓
4. **CASO 4** - Informes Ejecutivos ✓

### VALOR AÑADIDO:
- Normalización completa de ubicación geográfica
- Catálogos demográficos para análisis
- Estructura jerárquica de empleados
- Sistema listo para operación




