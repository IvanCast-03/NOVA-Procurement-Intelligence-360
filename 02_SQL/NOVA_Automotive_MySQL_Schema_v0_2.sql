-- ============================================================
-- NOVA AUTOMOTIVE SYSTEMS
-- Procurement Intelligence 360°
-- Modelo relacional MySQL 8.0 - Diseño v0.1
-- Datos sintéticos para portafolio y práctica analítica.
-- No representa operaciones reales.
-- ============================================================

CREATE DATABASE IF NOT EXISTS nova_procurement
  CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE nova_procurement;

-- ------------------------------------------------------------
-- 1. MASTER DATA (catálogos maestros)
-- ------------------------------------------------------------

CREATE TABLE IF NOT EXISTS dim_site (
  site_id VARCHAR(20) PRIMARY KEY,
  site_name VARCHAR(150) NOT NULL,
  site_type VARCHAR(40) NOT NULL,
  city VARCHAR(100),
  state_name VARCHAR(100),
  country VARCHAR(80) DEFAULT 'México',
  is_active BOOLEAN DEFAULT TRUE
);

CREATE TABLE IF NOT EXISTS dim_cost_center (
  cost_center_id VARCHAR(20) PRIMARY KEY,
  site_id VARCHAR(20) NOT NULL,
  cost_center_name VARCHAR(150) NOT NULL,
  functional_area VARCHAR(120),
  is_active BOOLEAN DEFAULT TRUE,
  CONSTRAINT fk_cc_site FOREIGN KEY (site_id) REFERENCES dim_site(site_id)
);

CREATE TABLE IF NOT EXISTS dim_buyer (
  buyer_id VARCHAR(20) PRIMARY KEY,
  buyer_role VARCHAR(120) NOT NULL,
  buyer_specialty VARCHAR(120),
  is_active BOOLEAN DEFAULT TRUE
);

CREATE TABLE IF NOT EXISTS dim_category (
  category_id VARCHAR(20) PRIMARY KEY,
  category_name VARCHAR(150) NOT NULL,
  procurement_type VARCHAR(30),
  default_buyer_id VARCHAR(20),
  is_active BOOLEAN DEFAULT TRUE,
  CONSTRAINT fk_category_buyer FOREIGN KEY (default_buyer_id) REFERENCES dim_buyer(buyer_id)
);

CREATE TABLE IF NOT EXISTS dim_subcategory (
  subcategory_id VARCHAR(20) PRIMARY KEY,
  category_id VARCHAR(20) NOT NULL,
  subcategory_name VARCHAR(150) NOT NULL,
  is_active BOOLEAN DEFAULT TRUE,
  CONSTRAINT fk_subcategory_category FOREIGN KEY (category_id) REFERENCES dim_category(category_id)
);

CREATE TABLE IF NOT EXISTS dim_supplier (
  supplier_id VARCHAR(20) PRIMARY KEY,
  supplier_name VARCHAR(180) NOT NULL,
  tax_id VARCHAR(30),
  supplier_type VARCHAR(50),
  country VARCHAR(80),
  state_name VARCHAR(100),
  city VARCHAR(100),
  primary_category_id VARCHAR(20),
  currency_code CHAR(3) DEFAULT 'MXN',
  payment_terms_days SMALLINT,
  supplier_status VARCHAR(40),
  is_active BOOLEAN DEFAULT TRUE,
  CONSTRAINT fk_supplier_category FOREIGN KEY (primary_category_id) REFERENCES dim_category(category_id)
);

CREATE TABLE IF NOT EXISTS dim_material (
  material_id VARCHAR(20) PRIMARY KEY,
  material_name VARCHAR(180) NOT NULL,
  category_id VARCHAR(20) NOT NULL,
  subcategory_id VARCHAR(20),
  material_type VARCHAR(60),
  specification VARCHAR(255),
  uom VARCHAR(20),
  abc_class CHAR(1),
  criticality VARCHAR(30),
  lead_time_days SMALLINT,
  standard_cost_mxn DECIMAL(18,2),
  material_status VARCHAR(40),
  CONSTRAINT fk_material_category FOREIGN KEY (category_id) REFERENCES dim_category(category_id),
  CONSTRAINT fk_material_subcategory FOREIGN KEY (subcategory_id) REFERENCES dim_subcategory(subcategory_id)
);

CREATE TABLE IF NOT EXISTS dim_service (
  service_id VARCHAR(20) PRIMARY KEY,
  service_name VARCHAR(180) NOT NULL,
  category_id VARCHAR(20) NOT NULL,
  subcategory_id VARCHAR(20),
  pricing_basis VARCHAR(80),
  billing_uom VARCHAR(30),
  contract_model VARCHAR(60),
  primary_sla_kpi VARCHAR(100),
  is_active BOOLEAN DEFAULT TRUE,
  CONSTRAINT fk_service_category FOREIGN KEY (category_id) REFERENCES dim_category(category_id),
  CONSTRAINT fk_service_subcategory FOREIGN KEY (subcategory_id) REFERENCES dim_subcategory(subcategory_id)
);

CREATE TABLE IF NOT EXISTS dim_equipment_type (
  equipment_type_id VARCHAR(20) PRIMARY KEY,
  equipment_name VARCHAR(180) NOT NULL,
  equipment_family VARCHAR(100),
  potential_financial_treatment VARCHAR(50),
  is_active BOOLEAN DEFAULT TRUE
);

CREATE TABLE IF NOT EXISTS dim_contract (
  contract_id VARCHAR(20) PRIMARY KEY,
  contract_name VARCHAR(180) NOT NULL,
  contract_type VARCHAR(80),
  supplier_id VARCHAR(20),
  start_date DATE,
  end_date DATE,
  contract_status VARCHAR(50),
  CONSTRAINT fk_contract_supplier FOREIGN KEY (supplier_id) REFERENCES dim_supplier(supplier_id)
);

CREATE TABLE IF NOT EXISTS dim_budget_line (
  budget_line_id VARCHAR(30) PRIMARY KEY,
  fiscal_year SMALLINT NOT NULL,
  site_id VARCHAR(20) NOT NULL,
  cost_center_id VARCHAR(20) NOT NULL,
  category_id VARCHAR(20) NOT NULL,
  buyer_id VARCHAR(20),
  financial_class VARCHAR(20),
  annual_budget_mxn DECIMAL(18,2) NOT NULL,
  budget_status VARCHAR(40),
  CONSTRAINT fk_budget_site FOREIGN KEY (site_id) REFERENCES dim_site(site_id),
  CONSTRAINT fk_budget_cc FOREIGN KEY (cost_center_id) REFERENCES dim_cost_center(cost_center_id),
  CONSTRAINT fk_budget_category FOREIGN KEY (category_id) REFERENCES dim_category(category_id),
  CONSTRAINT fk_budget_buyer FOREIGN KEY (buyer_id) REFERENCES dim_buyer(buyer_id)
);

CREATE TABLE IF NOT EXISTS dim_capex_project (
  capex_project_id VARCHAR(20) PRIMARY KEY,
  project_name VARCHAR(180) NOT NULL,
  site_id VARCHAR(20) NOT NULL,
  cost_center_id VARCHAR(20),
  requested_budget_mxn DECIMAL(18,2),
  approved_budget_mxn DECIMAL(18,2),
  project_status VARCHAR(50),
  planned_start_date DATE,
  planned_end_date DATE,
  CONSTRAINT fk_capex_site FOREIGN KEY (site_id) REFERENCES dim_site(site_id),
  CONSTRAINT fk_capex_cc FOREIGN KEY (cost_center_id) REFERENCES dim_cost_center(cost_center_id)
);

CREATE TABLE IF NOT EXISTS dim_date (
  date_key INT PRIMARY KEY,
  calendar_date DATE NOT NULL UNIQUE,
  calendar_year SMALLINT NOT NULL,
  quarter_number TINYINT NOT NULL,
  month_number TINYINT NOT NULL,
  month_name_es VARCHAR(20) NOT NULL,
  year_month_label CHAR(7) NOT NULL,
  is_weekend BOOLEAN NOT NULL
);

-- Puentes de capacidades y asignaciones: no implican aprobación automática.
CREATE TABLE IF NOT EXISTS bridge_supplier_material (
  supplier_id VARCHAR(20) NOT NULL,
  material_id VARCHAR(20) NOT NULL,
  candidate_rank TINYINT,
  technical_qualification_status VARCHAR(40),
  commercial_approval_status VARCHAR(40),
  is_preferred BOOLEAN DEFAULT FALSE,
  PRIMARY KEY (supplier_id, material_id),
  CONSTRAINT fk_bsm_supplier FOREIGN KEY (supplier_id) REFERENCES dim_supplier(supplier_id),
  CONSTRAINT fk_bsm_material FOREIGN KEY (material_id) REFERENCES dim_material(material_id)
);

CREATE TABLE IF NOT EXISTS bridge_buyer_category (
  buyer_id VARCHAR(20) NOT NULL,
  category_id VARCHAR(20) NOT NULL,
  assignment_status VARCHAR(40),
  PRIMARY KEY (buyer_id, category_id),
  CONSTRAINT fk_bbc_buyer FOREIGN KEY (buyer_id) REFERENCES dim_buyer(buyer_id),
  CONSTRAINT fk_bbc_category FOREIGN KEY (category_id) REFERENCES dim_category(category_id)
);

-- ------------------------------------------------------------
-- 2. TRANSACTIONAL DATA (operación de Procurement)
-- ------------------------------------------------------------

CREATE TABLE IF NOT EXISTS fact_pr_header (
  pr_id VARCHAR(20) PRIMARY KEY,
  request_date DATE NOT NULL,
  requested_by_area VARCHAR(120),
  site_id VARCHAR(20) NOT NULL,
  cost_center_id VARCHAR(20) NOT NULL,
  priority VARCHAR(30),
  pr_status VARCHAR(40),
  approval_date DATE,
  currency_code CHAR(3) DEFAULT 'MXN',
  CONSTRAINT fk_prh_site FOREIGN KEY (site_id) REFERENCES dim_site(site_id),
  CONSTRAINT fk_prh_cc FOREIGN KEY (cost_center_id) REFERENCES dim_cost_center(cost_center_id)
);

CREATE TABLE IF NOT EXISTS fact_pr_line (
  pr_line_id VARCHAR(24) PRIMARY KEY,
  pr_id VARCHAR(20) NOT NULL,
  line_number SMALLINT NOT NULL,
  category_id VARCHAR(20) NOT NULL,
  subcategory_id VARCHAR(20),
  item_type VARCHAR(30) NOT NULL,
  material_id VARCHAR(20),
  service_id VARCHAR(20),
  equipment_type_id VARCHAR(20),
  description VARCHAR(255),
  quantity_requested DECIMAL(18,3) NOT NULL,
  uom VARCHAR(20),
  estimated_unit_cost_mxn DECIMAL(18,2),
  estimated_line_value_mxn DECIMAL(18,2),
  need_by_date DATE,
  buyer_id VARCHAR(20),
  site_id VARCHAR(20) NOT NULL,
  cost_center_id VARCHAR(20) NOT NULL,
  financial_class VARCHAR(20),
  budget_line_id VARCHAR(30),
  capex_project_id VARCHAR(20),
  pr_line_status VARCHAR(40),
  CONSTRAINT uq_pr_line UNIQUE (pr_id, line_number),
  CONSTRAINT fk_prl_pr FOREIGN KEY (pr_id) REFERENCES fact_pr_header(pr_id),
  CONSTRAINT fk_prl_category FOREIGN KEY (category_id) REFERENCES dim_category(category_id),
  CONSTRAINT fk_prl_subcategory FOREIGN KEY (subcategory_id) REFERENCES dim_subcategory(subcategory_id),
  CONSTRAINT fk_prl_material FOREIGN KEY (material_id) REFERENCES dim_material(material_id),
  CONSTRAINT fk_prl_service FOREIGN KEY (service_id) REFERENCES dim_service(service_id),
  CONSTRAINT fk_prl_equipment FOREIGN KEY (equipment_type_id) REFERENCES dim_equipment_type(equipment_type_id),
  CONSTRAINT fk_prl_buyer FOREIGN KEY (buyer_id) REFERENCES dim_buyer(buyer_id),
  CONSTRAINT fk_prl_site FOREIGN KEY (site_id) REFERENCES dim_site(site_id),
  CONSTRAINT fk_prl_cc FOREIGN KEY (cost_center_id) REFERENCES dim_cost_center(cost_center_id),
  CONSTRAINT fk_prl_budget FOREIGN KEY (budget_line_id) REFERENCES dim_budget_line(budget_line_id),
  CONSTRAINT fk_prl_capex FOREIGN KEY (capex_project_id) REFERENCES dim_capex_project(capex_project_id)
);

CREATE TABLE IF NOT EXISTS fact_rfq_header (
  rfq_id VARCHAR(20) PRIMARY KEY,
  issue_date DATE NOT NULL,
  quote_due_date DATE,
  buyer_id VARCHAR(20) NOT NULL,
  category_id VARCHAR(20) NOT NULL,
  rfq_status VARCHAR(40),
  currency_code CHAR(3) DEFAULT 'MXN',
  CONSTRAINT fk_rfq_buyer FOREIGN KEY (buyer_id) REFERENCES dim_buyer(buyer_id),
  CONSTRAINT fk_rfq_category FOREIGN KEY (category_id) REFERENCES dim_category(category_id)
);

-- Una RFQ puede cubrir varias PR Lines y una PR Line puede participar en varias RFQ.
CREATE TABLE IF NOT EXISTS bridge_rfq_pr_line (
  rfq_id VARCHAR(20) NOT NULL,
  pr_line_id VARCHAR(24) NOT NULL,
  requested_quantity DECIMAL(18,3),
  PRIMARY KEY (rfq_id, pr_line_id),
  CONSTRAINT fk_rpl_rfq FOREIGN KEY (rfq_id) REFERENCES fact_rfq_header(rfq_id),
  CONSTRAINT fk_rpl_prline FOREIGN KEY (pr_line_id) REFERENCES fact_pr_line(pr_line_id)
);

CREATE TABLE IF NOT EXISTS fact_supplier_quote (
  quote_line_id VARCHAR(24) PRIMARY KEY,
  rfq_id VARCHAR(20) NOT NULL,
  supplier_id VARCHAR(20) NOT NULL,
  quoted_quantity DECIMAL(18,3),
  quoted_unit_price DECIMAL(18,2),
  quoted_line_value DECIMAL(18,2),
  currency_code CHAR(3) DEFAULT 'MXN',
  lead_time_days SMALLINT,
  payment_terms_days SMALLINT,
  quote_date DATE,
  quote_valid_until DATE,
  technical_compliance_status VARCHAR(40),
  commercial_status VARCHAR(40),
  awarded_quantity DECIMAL(18,3) DEFAULT 0,
  CONSTRAINT fk_quote_rfq FOREIGN KEY (rfq_id) REFERENCES fact_rfq_header(rfq_id),
  CONSTRAINT fk_quote_supplier FOREIGN KEY (supplier_id) REFERENCES dim_supplier(supplier_id)
);

CREATE TABLE IF NOT EXISTS fact_po_header (
  po_id VARCHAR(20) PRIMARY KEY,
  supplier_id VARCHAR(20) NOT NULL,
  po_date DATE NOT NULL,
  buyer_id VARCHAR(20) NOT NULL,
  site_id VARCHAR(20) NOT NULL,
  cost_center_id VARCHAR(20) NOT NULL,
  currency_code CHAR(3) DEFAULT 'MXN',
  payment_terms_days SMALLINT,
  po_status VARCHAR(40),
  contract_id VARCHAR(20),
  CONSTRAINT fk_poh_supplier FOREIGN KEY (supplier_id) REFERENCES dim_supplier(supplier_id),
  CONSTRAINT fk_poh_buyer FOREIGN KEY (buyer_id) REFERENCES dim_buyer(buyer_id),
  CONSTRAINT fk_poh_site FOREIGN KEY (site_id) REFERENCES dim_site(site_id),
  CONSTRAINT fk_poh_cc FOREIGN KEY (cost_center_id) REFERENCES dim_cost_center(cost_center_id),
  CONSTRAINT fk_poh_contract FOREIGN KEY (contract_id) REFERENCES dim_contract(contract_id)
);

CREATE TABLE IF NOT EXISTS fact_po_line (
  po_line_id VARCHAR(24) PRIMARY KEY,
  po_id VARCHAR(20) NOT NULL,
  pr_line_id VARCHAR(24),
  awarded_quote_line_id VARCHAR(24),
  line_number SMALLINT NOT NULL,
  category_id VARCHAR(20) NOT NULL,
  item_type VARCHAR(30) NOT NULL,
  material_id VARCHAR(20),
  service_id VARCHAR(20),
  equipment_type_id VARCHAR(20),
  quantity_ordered DECIMAL(18,3) NOT NULL,
  uom VARCHAR(20),
  unit_price DECIMAL(18,2) NOT NULL,
  line_value DECIMAL(18,2) NOT NULL,
  currency_code CHAR(3) DEFAULT 'MXN',
  financial_class VARCHAR(20),
  site_id VARCHAR(20) NOT NULL,
  cost_center_id VARCHAR(20) NOT NULL,
  budget_line_id VARCHAR(30),
  capex_project_id VARCHAR(20),
  promised_delivery_date DATE,
  CONSTRAINT uq_po_line UNIQUE (po_id, line_number),
  CONSTRAINT fk_pol_po FOREIGN KEY (po_id) REFERENCES fact_po_header(po_id),
  CONSTRAINT fk_pol_prline FOREIGN KEY (pr_line_id) REFERENCES fact_pr_line(pr_line_id),
  CONSTRAINT fk_pol_quote FOREIGN KEY (awarded_quote_line_id) REFERENCES fact_supplier_quote(quote_line_id),
  CONSTRAINT fk_pol_category FOREIGN KEY (category_id) REFERENCES dim_category(category_id),
  CONSTRAINT fk_pol_material FOREIGN KEY (material_id) REFERENCES dim_material(material_id),
  CONSTRAINT fk_pol_service FOREIGN KEY (service_id) REFERENCES dim_service(service_id),
  CONSTRAINT fk_pol_equipment FOREIGN KEY (equipment_type_id) REFERENCES dim_equipment_type(equipment_type_id),
  CONSTRAINT fk_pol_site FOREIGN KEY (site_id) REFERENCES dim_site(site_id),
  CONSTRAINT fk_pol_cc FOREIGN KEY (cost_center_id) REFERENCES dim_cost_center(cost_center_id),
  CONSTRAINT fk_pol_budget FOREIGN KEY (budget_line_id) REFERENCES dim_budget_line(budget_line_id),
  CONSTRAINT fk_pol_capex FOREIGN KEY (capex_project_id) REFERENCES dim_capex_project(capex_project_id)
);

CREATE TABLE IF NOT EXISTS fact_goods_receipt (
  gr_line_id VARCHAR(24) PRIMARY KEY,
  po_line_id VARCHAR(24) NOT NULL,
  receipt_date DATE NOT NULL,
  quantity_received DECIMAL(18,3) NOT NULL,
  quantity_accepted DECIMAL(18,3) NOT NULL,
  quantity_rejected DECIMAL(18,3) DEFAULT 0,
  receipt_status VARCHAR(40),
  site_id VARCHAR(20) NOT NULL,
  CONSTRAINT fk_gr_pol FOREIGN KEY (po_line_id) REFERENCES fact_po_line(po_line_id),
  CONSTRAINT fk_gr_site FOREIGN KEY (site_id) REFERENCES dim_site(site_id)
);

CREATE TABLE IF NOT EXISTS fact_invoice_header (
  invoice_id VARCHAR(24) PRIMARY KEY,
  supplier_id VARCHAR(20) NOT NULL,
  invoice_number VARCHAR(80),
  invoice_date DATE NOT NULL,
  due_date DATE,
  currency_code CHAR(3) DEFAULT 'MXN',
  invoice_status VARCHAR(40),
  match_status VARCHAR(50),
  CONSTRAINT uq_supplier_invoice UNIQUE (supplier_id, invoice_number),
  CONSTRAINT fk_invh_supplier FOREIGN KEY (supplier_id) REFERENCES dim_supplier(supplier_id)
);

CREATE TABLE IF NOT EXISTS fact_invoice_line (
  invoice_line_id VARCHAR(24) PRIMARY KEY,
  invoice_id VARCHAR(24) NOT NULL,
  po_line_id VARCHAR(24) NOT NULL,
  quantity_invoiced DECIMAL(18,3),
  unit_price DECIMAL(18,2),
  line_amount DECIMAL(18,2) NOT NULL,
  tax_amount DECIMAL(18,2) DEFAULT 0,
  CONSTRAINT fk_invl_invoice FOREIGN KEY (invoice_id) REFERENCES fact_invoice_header(invoice_id),
  CONSTRAINT fk_invl_pol FOREIGN KEY (po_line_id) REFERENCES fact_po_line(po_line_id)
);

CREATE TABLE IF NOT EXISTS fact_payment (
  payment_id VARCHAR(24) PRIMARY KEY,
  supplier_id VARCHAR(20) NOT NULL,
  payment_date DATE NOT NULL,
  currency_code CHAR(3) DEFAULT 'MXN',
  payment_amount DECIMAL(18,2) NOT NULL,
  payment_method VARCHAR(40),
  payment_status VARCHAR(40),
  CONSTRAINT fk_payment_supplier FOREIGN KEY (supplier_id) REFERENCES dim_supplier(supplier_id)
);

-- Permite que un pago liquide varias facturas y que una factura reciba varios pagos.
CREATE TABLE IF NOT EXISTS bridge_payment_invoice (
  payment_application_id VARCHAR(24) PRIMARY KEY,
  payment_id VARCHAR(24) NOT NULL,
  invoice_id VARCHAR(24) NOT NULL,
  applied_amount DECIMAL(18,2) NOT NULL,
  CONSTRAINT fk_pia_payment FOREIGN KEY (payment_id) REFERENCES fact_payment(payment_id),
  CONSTRAINT fk_pia_invoice FOREIGN KEY (invoice_id) REFERENCES fact_invoice_header(invoice_id)
);

CREATE TABLE IF NOT EXISTS fact_inventory_movement (
  inventory_movement_id VARCHAR(24) PRIMARY KEY,
  movement_date DATE NOT NULL,
  material_id VARCHAR(20) NOT NULL,
  site_id VARCHAR(20) NOT NULL,
  movement_type VARCHAR(40) NOT NULL,
  gr_line_id VARCHAR(24),
  quantity_in DECIMAL(18,3) DEFAULT 0,
  quantity_out DECIMAL(18,3) DEFAULT 0,
  unit_cost_mxn DECIMAL(18,2),
  movement_value_mxn DECIMAL(18,2),
  CONSTRAINT fk_im_material FOREIGN KEY (material_id) REFERENCES dim_material(material_id),
  CONSTRAINT fk_im_site FOREIGN KEY (site_id) REFERENCES dim_site(site_id),
  CONSTRAINT fk_im_gr FOREIGN KEY (gr_line_id) REFERENCES fact_goods_receipt(gr_line_id)
);

CREATE TABLE IF NOT EXISTS fact_quality_event (
  quality_event_id VARCHAR(24) PRIMARY KEY,
  event_date DATE NOT NULL,
  supplier_id VARCHAR(20) NOT NULL,
  po_line_id VARCHAR(24) NOT NULL,
  gr_line_id VARCHAR(24),
  material_id VARCHAR(20),
  issue_type VARCHAR(80),
  quantity_affected DECIMAL(18,3),
  disposition VARCHAR(80),
  estimated_cost_impact_mxn DECIMAL(18,2),
  CONSTRAINT fk_qe_supplier FOREIGN KEY (supplier_id) REFERENCES dim_supplier(supplier_id),
  CONSTRAINT fk_qe_pol FOREIGN KEY (po_line_id) REFERENCES fact_po_line(po_line_id),
  CONSTRAINT fk_qe_gr FOREIGN KEY (gr_line_id) REFERENCES fact_goods_receipt(gr_line_id),
  CONSTRAINT fk_qe_material FOREIGN KEY (material_id) REFERENCES dim_material(material_id)
);

-- ------------------------------------------------------------
-- 3. ÍNDICES PARA CONSULTAS Y ANÁLISIS
-- Se crean solo si todavía no existen, para permitir reejecutar el script.
-- ------------------------------------------------------------
DROP PROCEDURE IF EXISTS nova_add_index_if_missing;
DELIMITER $$
CREATE PROCEDURE nova_add_index_if_missing(
  IN p_table_name VARCHAR(64),
  IN p_index_name VARCHAR(64),
  IN p_columns_sql VARCHAR(255)
)
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM information_schema.statistics
    WHERE table_schema = DATABASE()
      AND table_name = p_table_name
      AND index_name = p_index_name
  ) THEN
    SET @nova_index_sql = CONCAT(
      'CREATE INDEX ', p_index_name,
      ' ON ', p_table_name, ' (', p_columns_sql, ')'
    );
    PREPARE nova_index_stmt FROM @nova_index_sql;
    EXECUTE nova_index_stmt;
    DEALLOCATE PREPARE nova_index_stmt;
  END IF;
END$$
DELIMITER ;

CALL nova_add_index_if_missing('fact_pr_header', 'ix_pr_date', 'request_date');
CALL nova_add_index_if_missing('fact_pr_line', 'ix_prl_category', 'category_id');
CALL nova_add_index_if_missing('fact_pr_line', 'ix_prl_site_cc', 'site_id, cost_center_id');
CALL nova_add_index_if_missing('fact_rfq_header', 'ix_rfq_issue_date', 'issue_date');
CALL nova_add_index_if_missing('fact_supplier_quote', 'ix_quote_supplier', 'supplier_id');
CALL nova_add_index_if_missing('fact_po_header', 'ix_po_date', 'po_date');
CALL nova_add_index_if_missing('fact_po_header', 'ix_po_supplier_date', 'supplier_id, po_date');
CALL nova_add_index_if_missing('fact_po_line', 'ix_pol_category', 'category_id');
CALL nova_add_index_if_missing('fact_goods_receipt', 'ix_gr_date', 'receipt_date');
CALL nova_add_index_if_missing('fact_invoice_header', 'ix_invoice_date_due', 'invoice_date, due_date');
CALL nova_add_index_if_missing('fact_payment', 'ix_payment_date', 'payment_date');
CALL nova_add_index_if_missing('fact_inventory_movement', 'ix_inventory_date_material', 'movement_date, material_id');
CALL nova_add_index_if_missing('fact_quality_event', 'ix_quality_date_supplier', 'event_date, supplier_id');

DROP PROCEDURE IF EXISTS nova_add_index_if_missing;

-- ------------------------------------------------------------
-- 4. REGLAS DE NEGOCIO PARA VALIDACIÓN (documentación)
-- ------------------------------------------------------------
-- A. PO line debe tener una fuente válida: PR line, contrato o excepción aprobada.
-- B. La suma de cantidades recibidas no debe exceder la cantidad ordenada,
--    salvo tolerancia documentada.
-- C. Quantity_accepted + quantity_rejected = quantity_received.
-- D. La suma de Payment Applications no debe exceder el pago ni el saldo de factura.
-- E. Supplier de Invoice debe coincidir con Supplier de PO relacionado.
-- F. Direct/Indirect y CAPEX/OPEX son clasificaciones distintas.
-- G. Los KPIs de Supplier se calculan a partir de hechos; no se inventan en catálogos.
-- H. No usar Supplier Candidate Rank como Supplier Performance Score.
-- I. Los montos históricos y presupuestos simulados deben identificarse como sintéticos.
