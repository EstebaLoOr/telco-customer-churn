## **🧩 1\. Contexto del problema**

* **Objetivo del proyecto:**  
  * Identificar factores que influyen en el churn de clientes  
* **Tipo de problema:**  
  * Análisis exploratorio y diagnóstico  
* **Impacto de negocio:**  
  * Es necesario reducir el churn del negocio para mejorar la retención de los clientes e impactar positivamente en las ganancias generadas

---

## **📦 2\. Descripción del dataset**

* Fuente de datos:  
  *  Kaggle  
* Número de registros:   
  * 7185 filas  
* Número de variables:   
  * 22 columnas, 1 variable objetivo (churn), 21 variables predictoras  
* Descripción general de variables clave:

  ### **🔑 Variable objetivo**

* **churn:** Indica si el cliente canceló el servicio (yes/no)

  ---

  ### **👤 Variables demográficas**

* **gender:** Género del cliente  
* **senior\_citizen:** Indica si el cliente es adulto mayor (0/1)  
* **partner / dependents:** Información sobre relaciones familiares

  ---

  ### **📞 Servicios contratados**

* **phone\_service / multiple\_lines:** Servicios telefónicos  
* **internet\_service:** Tipo de servicio (dsl, fiber optic, no)  
* **online\_security, online\_backup, device\_protection, tech\_support, streaming\_tv, streaming\_movies:** Servicios adicionales

  ---

  ### 

  ### **💳 Información contractual**

* **contract:** Tipo de contrato (mensual, anual, etc.)  
* **payment\_method:** Método de pago  
* **paperless\_billing:** Facturación digital

  ---

  ### **💰 Variables económicas**

* **monthly\_charges:** Cargo mensual  
* **total\_charges:** Cargo total acumulado

  ---

  ### **🧠 Variable adicional**

* **customer\_feedback:** Comentarios del cliente (puede contener valores nulos)


---

## **🧹 3\. Limpieza de datos (Data Cleaning)**

### **3.1 Valores nulos**

* Columnas afectadas:   
  1. Valores vacíos no NULL de la columna customer\_id  
  2. Valores nulos en total\_charges como 0  
  3. Valores nulos en senior\_citizen  
* % de impacto:   
  1. \~2%   
  2. \~1%  
  3. \~1%  
* Decisión tomada:  
- [x] Eliminación  
- [x] Imputación  
* Justificación:   
  1. Se optó por crear una nueva tabla (final\_dataset) sin los nulos de esa columna, ya que no había manera de recuperar los datos faltantes   
  2. Se imputaron valores nulos en total\_charges como 0, asumiendo clientes nuevos.  
  3. Se imputaron valores nulos en senior\_citizen con la moda (0), al representar la categoría mayoritaria.  
     ---

### **3.2 Duplicados**

* Definición de duplicado: existencia de dos o más registros, filas o archivos idénticos (o muy similares) dentro de un conjunto de datos  
* Acción tomada: Eliminación  
* Resultado: Se creó una nueva tabla (final\_dataset\_dedub) sin 276 filas exactamente idénticas

---

### **3.3 Tipos de datos**

* Cambios realizados:  
  * Se convirtieron columnas numéricas que tenían el formato de ‘TEXT’ a su tipo numérico apropiado (INT y DECIMAL)  
  * Se convirtieron columnas con formato ‘TEXT’ a formato VARCHAR con una longitud adecuada al tipo de información   
* Columnas afectadas:   
  * Texto a numérico → tenure, monthly\_charges, total\_charges  
  * Texto a varchar → gender, partner, dependents, phone\_service, multiple\_lines, internet\_service, online\_security, online\_backup, device\_protection, tech\_support, streaming\_tv, streaming\_movies, contract, paperless\_billing, payment\_method, churn  
* Justificación:  
  * En las columnas numéricas, fue para evitar problemas a la hora de usar cálculos y agregaciones.  
  * En las columnas VARCHAR fue debido a que quería mantener la eficiencia en operaciones con filtros, agrupaciones y joins.  
  * La longitud de los campos VARCHAR se definió en función del tamaño máximo observado en los datos

---

### **3.4 Formatos consistentes**

* Acciones:  
  * TRIM  
  * LOWER  
  * Estandarización de categorías  
* Problemas detectados:  
  *  Las celdas vacías tenían texto tipo (‘’) en lugar de NULL  
  * Los strings no estaban estandarizados en LOWER()  
  * Había columnas con categorías adicionales como "no internet service"  
* Soluciones aplicadas:  
  * Las celdas vacías se cambiaron a tipo NULL para un mejor manejo posterior  
  * Se aplicó la función LOWER() a las columnas tipo VARCHAR  
  * Se aplicó la función TRIM() a todas las columnas  
  * Valores tipo "no internet service" fueron cambiados a ‘no para una representación binaria consistente (yes/no)

---

### 

### 

### **3.5 Outliers**

* Variables analizadas:  
  * Se analizaron los rangos de columnas tipo INT y DECIMAL, para   
* Método usado (IQR, percentiles, etc.): Se utilizó un enfoque de **inspección directa y análisis lógico** para identificar posibles valores atípicos  
* Decisión tomada: No se aplicó tratamiento de outliers, ya que estos representan variabilidad real del negocio.  
* Justificación: Los valores extremos identificados no muestran evidencia de valores extremos ni fuera de lo normal

---

### **3.6 Validación lógica**

* Reglas aplicadas:  
  *  internet\_service \= 'no' → servicios \= 'no'  
  * phone\_service \= ‘no’ → multiple\_lines \= ‘no’  
* Resultados: No se detectaron inconsistencias lógicas en los servicios  
* Acciones tomadas (si hubo inconsistencias): No fue necesario realizar ajustes, ya que los datos cumplen con las reglas de negocio esperadas.

---

## **📊 4\. Análisis Exploratorio (EDA)**

### **4.1 Variable objetivo**

* Distribución:  
  * La tasa de churn es de \~ 26.5%  
  * La tasa de retención es de \~73.5%  
* Insights iniciales:  
  * Aproximadamente 1 de cada 4 clientes cancela el servicio  
  * Existe un margen significativo de mejora en retención  
  * El churn es un problema relevante para el negocio  
    

---

### **4.2 Análisis univariado**

* Variables clave:  
  * contract  
  * payment\_method  
  * tenure  
* Hallazgos:  
  * El \~55% de los clientes tienen un contrato month-to-month  
  * 3899 de los clientes tienen un tipo de pago manual, comparado contra los 3003 de los clientes que tienen un tipo de pago automático  
  * El \~31% de los clientes tiene menos de 12 meses con el servicio

---

### **4.3 Análisis bivariado**

* Relación con variable objetivo:  
  * contract vs churn  
  * payment\_method vs churn  
  * monthly\_charges (cuartiles) vs churn  
  * tenure (cuartiles) vs churn  
  * tenure (cuartiles) vs contract  vs churn  
      
* Variables más relevantes:  
  * **contract** (impacto más fuerte)  
  * **tenure**  
  * **payment\_method**  
  * **monthly\_charges**  
      
* Insights:  
  * Los contratos **month-to-month** presentan el mayor churn (\~42.6%)  
  * Los pagos manuales tienen mayor churn (\~34.5%) vs automáticos (\~16%)  
  * El churn aumenta con el precio hasta el cuartil 3 y luego disminuye  
  * Los clientes nuevos presentan el mayor churn (\~50%), disminuyendo significativamente con la antigüedad  
  * La combinación de bajo compromiso (contratos mensuales) y baja antigüedad genera un segmento altamente vulnerable a la cancelación.

---

### **4.4 Insights clave**

* Insight 1: El tipo de contrato y la antigüedad del cliente son los principales causantes de churn, ya que los clientes con contratos **month-to-month** y baja antigüedad presentan mayor flexibilidad para cancelar y aún no han desarrollado un vínculo sólido con el servicio  
* Insight 2: La fricción en el proceso de pago influye en la retención, ya que los clientes con métodos de pago manual presentan una mayor tasa de churn en comparación con aquellos que utilizan pagos automáticos  
* Insight 3: La relación entre el costo del servicio y el churn no es completamente lineal, ya que aunque el churn aumenta en los segmentos de precio medio-alto, los clientes con mayor nivel de gasto presentan una menor tasa de cancelación

---

## **⚙️ 5\. Feature Engineering (si aplica)**

* Variables creadas:  
  * **tenure\_quartile**  
  * **monthly\_charges\_quartile**  
  * **payment\_type**  
* Justificación:  
  * Estas variables fueron creadas para facilitar la segmentación del comportamiento de los clientes y permitir identificar patrones de churn en diferentes niveles de antigüedad, gasto y tipo de pago.

---

## **🤖 6\. Modelado (si aplica)**

* Modelos utilizados: No se implementaron modelos predictivos en este proyecto.  
* Métricas: No aplica  
* Resultados: El proyecto se centró en análisis exploratorio de datos y la identificación de patrones mediantes segmentación

---

## **📈 7\. Conclusiones**

* Principales hallazgos:  
  * Se identificó que los clientes con contratos **month-to-month** presentan las tasas más altas de churn  
  * Los clientes con menor antigüedad tienen una probabilidad significativamente mayor de cancelar el servicio  
  * Los métodos de pago manuales están asociados a mayores tasas de churn  
  * Se detectó que la relación entre precio y churn no es completamente lineal, ya que los clientes de mayor gasto presentan mayor retención  
      
* Variables más influyentes:  
  * contract  
  * tenure  
  * payment\_method  
  * monthly\_charges  
      
* Limitaciones del análisis:  
  * El análisis presenta distintas limitaciones, incluyendo:  
    * La segmentación mediante cuartiles simplifica la distribución de los datos, lo que podría ocultar variaciones más específicas dentro de cada grupo  
    * No se implementaron modelos predictivos  
    * El posible que existan variables que no fueron incluidas en el dataset, como “fecha”, que pudieran haber influido en el churn

---

## **🚀 8\. Recomendaciones**

* Acciones sugeridas:  
  * **Incentivar contratos de largo plazo (one year / two year):** Implementar beneficios como descuentos, meses gratis o servicios adicionales para clientes que opten por contratos de mayor duración, con el objetivo de aumentar el compromiso  
  * **Fortalecer la retención en clientes nuevos (onboarding):** Diseñar estrategias durante los primeros meses del cliente, como seguimiento personalizado, guías de uso o promociones iniciales, para asegurar que perciban el valor del servicio desde el inicio  
  * **Promover el uso de pagos automáticos:** Incentivar el cambio hacia métodos de pago automáticos mediante beneficios o simplificación del proceso, reduciendo la fricción operativa y mejorando la experiencia del cliente  
      
* Impacto esperado:  
  * Incremento en la tasa de retención de clientes  
  * Reducción del churn en segmentos de alto riesgo (clientes nuevos y contratos mensuales)  
  * Mejora en la estabilidad de los ingresos recurrentes  
  * Mayor satisfacción del cliente al reducir fricciones en el proceso de pago

