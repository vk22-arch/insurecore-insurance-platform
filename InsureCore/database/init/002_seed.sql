INSERT INTO products(code,name,description,base_rate,deductible,max_coverage) VALUES
('AUTO_BASIC','Auto Basic','Synthetic motor protection',0.01250,500,500000),
('HOME_PLUS','Home Plus','Synthetic home protection',0.00800,1000,2000000),
('HEALTH_CORE','Health Core','Synthetic health protection',0.01500,250,1000000)
ON CONFLICT(code) DO NOTHING;
-- Demo password hash is bcrypt for InsureCore@123. Change these accounts before any shared deployment.
INSERT INTO users(email,password_hash,full_name,role) VALUES
('admin@insurecore.local','DEMO_HASH_PENDING','Demo Administrator','ADMIN'),
('agent@insurecore.local','DEMO_HASH_PENDING','Demo Agent','AGENT'),
('underwriter@insurecore.local','DEMO_HASH_PENDING','Demo Underwriter','UNDERWRITER'),
('claims@insurecore.local','DEMO_HASH_PENDING','Demo Claims Officer','CLAIMS_OFFICER'),
('finance@insurecore.local','DEMO_HASH_PENDING','Demo Finance Officer','FINANCE_OFFICER'),
('customer@insurecore.local','DEMO_HASH_PENDING','Demo Policyholder','POLICYHOLDER')
ON CONFLICT(email) DO NOTHING;
