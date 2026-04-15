BEGIN;
DROP TABLE IF EXISTS public.audit_logs, public.uploads, public.project_files, public.project_records, public.person_requirements, public.persons, public.contract_references, public.processors, public.projects, public.profiles, public.departments CASCADE;
DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
DROP FUNCTION IF EXISTS public.update_record_updated_at(), public.handle_new_user(), public.is_user_admin(UUID), public.update_profiles_updated_at();
COMMIT;

BEGIN;

CREATE TABLE public.departments (
  id SERIAL PRIMARY KEY,
  name VARCHAR(100) NOT NULL UNIQUE,
  description TEXT,
  created_at TIMESTAMP DEFAULT now(),
  updated_at TIMESTAMP DEFAULT now()
);

CREATE TABLE public.contract_references (
  id SERIAL PRIMARY KEY,
  reference_no VARCHAR(100) UNIQUE NOT NULL,
  project VARCHAR(255) NOT NULL,
  name VARCHAR(255) NOT NULL,
  address TEXT,
  tin_number VARCHAR(50),
  position VARCHAR(255),
  rate DECIMAL(12, 2),
  duration_of_project VARCHAR(100),
  created_at TIMESTAMP DEFAULT now(),
  updated_at TIMESTAMP DEFAULT now()
);

CREATE TABLE public.profiles (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  username VARCHAR(100) UNIQUE,
  role TEXT CHECK(role IN ('admin','user','pending')) DEFAULT 'pending',
  status TEXT CHECK(status IN ('pending','approved','rejected')) DEFAULT 'pending',
  department_id INT REFERENCES public.departments(id),
  full_name VARCHAR(255),
  avatar_url TEXT,
  created_at TIMESTAMP DEFAULT now(),
  updated_at TIMESTAMP DEFAULT now()
);

CREATE TABLE public.persons (
  id SERIAL PRIMARY KEY,
  surname VARCHAR(100) NOT NULL,
  first_name VARCHAR(100) NOT NULL,
  extension_name VARCHAR(50),
  middle_name VARCHAR(100),
  date_of_birth DATE,
  date_of_birth_note VARCHAR(255),
  place_of_birth TEXT,
  sex VARCHAR(20) CHECK(sex IN ('Male', 'Female', 'Other')),
  civil_status VARCHAR(50) CHECK(civil_status IN ('Single', 'Married', 'Divorced', 'Widowed', 'Separated', 'Other')),
  height VARCHAR(50),
  unit VARCHAR(255),
  contract_reference_id INTEGER REFERENCES public.contract_references(id) ON DELETE SET NULL,
  created_at TIMESTAMP DEFAULT now(),
  updated_at TIMESTAMP DEFAULT now()
);

CREATE TABLE public.person_requirements (
  id SERIAL PRIMARY KEY,
  person_id INTEGER REFERENCES public.persons(id) ON DELETE CASCADE NOT NULL,
  record_number VARCHAR(50) UNIQUE,
  tax_exemption_name VARCHAR(255),
  tax_exemption_tin VARCHAR(50),
  tax_exemption_notarized VARCHAR(10) CHECK(tax_exemption_notarized IN ('Yes', 'No')),
  tax_exemption_contact VARCHAR(50),
  pds_status VARCHAR(20) DEFAULT 'Pending' CHECK(pds_status IN ('Submitted', 'Pending', 'For Verification', 'Missing')),
  oath_data_privacy_status VARCHAR(20) DEFAULT 'Pending' CHECK(oath_data_privacy_status IN ('Submitted', 'Pending', 'For Verification', 'Missing')),
  confidentiality_status VARCHAR(20) DEFAULT 'Pending' CHECK(confidentiality_status IN ('Submitted', 'Pending', 'For Verification', 'Missing')),
  sworn_statement_relatives_status VARCHAR(20) DEFAULT 'Pending' CHECK(sworn_statement_relatives_status IN ('Submitted', 'Pending', 'For Verification', 'Missing')),
  nbi_clearance_status VARCHAR(20) DEFAULT 'Pending' CHECK(nbi_clearance_status IN ('Submitted', 'Pending', 'For Verification', 'Missing')),
  police_clearance_status VARCHAR(20) DEFAULT 'Pending' CHECK(police_clearance_status IN ('Submitted', 'Pending', 'For Verification', 'Missing')),
  school_credentials_status VARCHAR(20) DEFAULT 'Pending' CHECK(school_credentials_status IN ('Submitted', 'Pending', 'For Verification', 'Missing')),
  medical_certificate_status VARCHAR(20) DEFAULT 'Pending' CHECK(medical_certificate_status IN ('Submitted', 'Pending', 'For Verification', 'Missing')),
  contract_status VARCHAR(20) DEFAULT 'Pending' CHECK(contract_status IN ('Submitted', 'Pending', 'For Verification', 'Missing')),
  oath_status VARCHAR(20) DEFAULT 'Pending' CHECK(oath_status IN ('Submitted', 'Pending', 'For Verification', 'Missing')),
  stamp_status VARCHAR(20) DEFAULT 'Pending' CHECK(stamp_status IN ('Submitted', 'Pending', 'For Verification', 'Missing')),
  income_declaration_status VARCHAR(20) DEFAULT 'Pending' CHECK(income_declaration_status IN ('Submitted', 'Pending', 'For Verification', 'Missing')),
  payment_status VARCHAR(50) DEFAULT 'Pending' CHECK(payment_status IN ('Pending', 'Partial', 'Paid', 'Overdue')),
  pds_balance DECIMAL(12, 2) DEFAULT 0,
  balance DECIMAL(12, 2) DEFAULT 0,
  remarks TEXT,
  nbi_expiration_date DATE,
  police_expiration_date DATE,
  medical_release_date DATE,
  integrity_score INTEGER CHECK(integrity_score BETWEEN 1 AND 5),
  transparency_score INTEGER CHECK(transparency_score BETWEEN 1 AND 5),
  adaptability_score INTEGER CHECK(adaptability_score BETWEEN 1 AND 5),
  courtesy_score INTEGER CHECK(courtesy_score BETWEEN 1 AND 5),
  human_relations_score INTEGER CHECK(human_relations_score BETWEEN 1 AND 5),
  initiative_score INTEGER CHECK(initiative_score BETWEEN 1 AND 5),
  stress_tolerance_score INTEGER CHECK(stress_tolerance_score BETWEEN 1 AND 5),
  punctuality_score INTEGER CHECK(punctuality_score BETWEEN 1 AND 5),
  attendance_score INTEGER CHECK(attendance_score BETWEEN 1 AND 5),
  policy_interpretation_score INTEGER CHECK(policy_interpretation_score BETWEEN 1 AND 5),
  behavioral_comments TEXT,
  supervisor_name VARCHAR(255),
  cosw_name VARCHAR(255),
  assessment_date DATE,
  pds_file_path TEXT,
  pds_original_filename TEXT,
  pds_uploaded_at TIMESTAMP,
  created_at TIMESTAMP DEFAULT now(),
  updated_at TIMESTAMP DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.uploads (
  id SERIAL PRIMARY KEY,
  user_id UUID REFERENCES public.profiles(id) ON DELETE CASCADE,
  department_id INT REFERENCES public.departments(id),
  original_filename TEXT NOT NULL,
  stored_filename TEXT NOT NULL,
  file_type TEXT CHECK(file_type IN ('excel','word','csv')),
  file_size INT NOT NULL,
  validation_status TEXT CHECK(validation_status IN ('valid','rejected','pending')) DEFAULT 'pending',
  validation_notes TEXT,
  validated_by UUID REFERENCES public.profiles(id),
  validated_at TIMESTAMP,
  uploaded_at TIMESTAMP DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.processors (
  id SERIAL PRIMARY KEY,
  processor_id VARCHAR(50) UNIQUE NOT NULL,
  full_name VARCHAR(255) NOT NULL,
  type VARCHAR(20) CHECK(type IN ('office-based', 'field-based')) NOT NULL,
  email VARCHAR(255),
  phone VARCHAR(50),
  created_at TIMESTAMP DEFAULT now(),
  updated_at TIMESTAMP DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.projects (
  id SERIAL PRIMARY KEY,
  project_code VARCHAR(50) UNIQUE NOT NULL,
  project_name VARCHAR(255) NOT NULL,
  description TEXT,
  is_active BOOLEAN DEFAULT true,
  created_at TIMESTAMP DEFAULT now(),
  updated_at TIMESTAMP DEFAULT now()
);

INSERT INTO public.departments (name) VALUES ('Research'), ('Analytics'), ('IT');
INSERT INTO public.contract_references (reference_no, project, name, tin_number, position) VALUES
  ('CR-001', 'NCR V South', 'John Doe', '1234567890', 'Researcher'),
  ('CR-002', 'NCR V South', 'Jane Smith', '0987654321', 'Data Analyst');

INSERT INTO public.persons (surname, first_name, sex, civil_status, unit) VALUES
  ('Doe', 'John', 'Male', 'Single', 'Research'),
  ('Smith', 'Jane', 'Female', 'Married', 'Analytics'),
  ('Garcia', 'Maria', 'Female', 'Single', 'IT'),
  ('Santos', 'Pedro', 'Male', 'Married', 'Research'),
  ('Reyes', 'Ana', 'Female', 'Single', 'Analytics'),
  ('Lim', 'David', 'Male', 'Divorced', 'IT'),
  ('Tan', 'Liza', 'Female', 'Single', 'Research'),
  ('Cruz', 'Robert', 'Male', 'Married', 'Analytics'),
  ('Dela Cruz', 'Emma', 'Female', 'Single', 'IT'),
  ('Villanueva', 'Mark', 'Male', 'Single', 'Research');

INSERT INTO public.person_requirements (person_id, record_number, payment_status) VALUES
  (1, 'PR-001', 'Pending'),
  (2, 'PR-002', 'Paid'),
  (3, 'PR-003', 'Partial'),
  (4, 'PR-004', 'Pending'),
  (5, 'PR-005', 'Paid'),
  (6, 'PR-006', 'Partial'),
  (7, 'PR-007', 'Pending'),
  (8, 'PR-008', 'Paid'),
  (9, 'PR-009', 'Partial'),
  (10, 'PR-010', 'Pending');

-- Functions & Triggers
CREATE OR REPLACE FUNCTION public.update_record_updated_at() RETURNS TRIGGER AS $$
BEGIN NEW.updated_at = now(); RETURN NEW; END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION public.handle_new_user() RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO public.profiles (id, username) VALUES (NEW.id, NEW.email) ON CONFLICT DO NOTHING;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE TRIGGER on_auth_user_created AFTER INSERT ON auth.users FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- Triggers
CREATE TRIGGER update_persons_updated_at BEFORE UPDATE ON public.persons FOR EACH ROW EXECUTE FUNCTION public.update_record_updated_at();
CREATE TRIGGER update_person_requirements_updated_at BEFORE UPDATE ON public.person_requirements FOR EACH ROW EXECUTE FUNCTION public.update_record_updated_at();

-- RLS & Indexes
ALTER TABLE public.persons ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.person_requirements ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;

CREATE POLICY select_persons ON public.persons FOR SELECT USING (true);
CREATE POLICY insert_persons ON public.persons FOR INSERT WITH CHECK (true);
CREATE POLICY update_persons ON public.persons FOR UPDATE USING (true);

CREATE POLICY select_person_requirements ON public.person_requirements FOR SELECT USING (true);
CREATE POLICY insert_person_requirements ON public.person_requirements FOR INSERT WITH CHECK (true);
CREATE POLICY update_person_requirements ON public.person_requirements FOR UPDATE USING (true);

CREATE INDEX idx_persons_unit ON public.persons(unit);
CREATE INDEX idx_person_requirements_person_id ON public.person_requirements(person_id);

COMMIT;



