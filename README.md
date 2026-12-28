# Coffee Shop Sales Análisis (Enero – Junio 2023)

Análisis de ventas diarias, rendimiento por tienda y evolución mensual construido con MySQL, Power BI Desktop y DAX.

RESUMEN EJECUTIVO:

- Ventas totales: $698.812,33
- Órdenes totales: 149.116
- Ticket promedio: $4,69
- Tiendas analizadas: Hell's Kitchen, Astoria y Lower Manhattan

ARQUITECTURA Y FLUJO DE DATOS:

1. Base de datos : 'coffee_dw'
2. Vistas: 'ventas_compacto' (control y conciliación) y 'ventas_diarias_kpis' (agregación diaria por tienda y categoría).
3. Conexión: carga directa a Power BI Desktop mediante 'MySQL Connector/NET'.
4. Modelo en estrella: 'DimDate' relacionada a 'Ventas_diarias[tx_date]'

MEDIDAS DAX:

1. Variación Mensual = VAR MesAnterior = CALCULATE([Ventas], DATEADD(DimDate[Date], -1, MONTH))
			RETURN
    			IF( HASONEVALUE(DimDate[MesNum]),
        		DIVIDE([Ventas] - MesAnterior, MesAnterior))

2. Ventas = SUM(Ventas_diarias[total_revenue])

3. Orders = SUM(Ventas_diarias[total_orders])

4. Ticket Promedio = DIVIDE(SUM('Ventas_diarias'[total_revenue]), SUM('Ventas_diarias'[total_orders]))



HALLAZGOS CLAVE:

- Caída puntual en febrero (-6,77%): baja respecto a enero antes de iniciar la recuperación sostenida.
- Aceleración en mayo (+31,77%): mayor salto mensual del semestre, empujado por bebidas calientes y panadería.
- Concentración por categoría: 'Coffee' lidera el ingreso acumulado, seguida por 'Tea' y 'Bakery'.

ESTRUCTURA DEL REPOSITORIO:

- Proyecto_Coffee_Shop.pbix — Informe interactivo.
- Poryecto Coffee_Shop.sql — Script completo en MySQL ('coffee_dw') que incluye las siguientes vistas: 
'ventas_compacto': limpieza, conversión de fecha/hora y cálculo de 'gross_revenue'. 
'ventas_diarias_kpis': agregación diaria por tienda y categoría para el modelo en Power BI.
- Captura_Dashboard.png — Captura principal del reporte.
- Captura_Modelo_ConTablaCalendario.png — Captura del Modelo.


![Dashboard](Captura_Dashboard.png)
![Modelo Estrella](Captura_Modelo_Estrella.png)
