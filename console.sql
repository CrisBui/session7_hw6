
CREATE TABLE patients (
                          patient_id SERIAL PRIMARY KEY,
                          full_name VARCHAR(100),
                          phone VARCHAR(20),
                          city VARCHAR(50),
                          symptoms TEXT[]
);

CREATE TABLE doctors (
                         doctor_id SERIAL PRIMARY KEY,
                         full_name VARCHAR(100),
                         department VARCHAR(50)
);

CREATE TABLE appointments (
                              appointment_id SERIAL PRIMARY KEY,
                              patient_id INT REFERENCES patients(patient_id) ON DELETE CASCADE,
                              doctor_id INT REFERENCES doctors(doctor_id) ON DELETE CASCADE,
                              appointment_date DATE,
                              diagnosis VARCHAR(200),
                              fee NUMERIC(10,2)
);


-- 2.1. Thêm dữ liệu cho bảng patients (5 bệnh nhân kèm mảng triệu chứng)
INSERT INTO patients (full_name, phone, city, symptoms) VALUES
    ('Nguyễn Trần Minh Anh', '0912345678', 'Hà Nội', ARRAY['Ho', 'Sốt', 'Đau họng']),
    ('Phạm Hoàng Long', '0987654321', 'TP. Hồ Chí Minh', ARRAY['Đau đầu', 'Chóng mặt']),
    ('Lê Thị Thanh Thủy', '0905123456', 'Đà Nẵng', ARRAY['Đau dạ dày', 'Buồn nôn']),
    ('Trần Đức Toàn', '0934567890', 'Hải Phòng', ARRAY['Khó thở', 'Tức ngực']),
    ('Vũ Thu Hà', '0977123456', 'Cần Thơ', ARRAY['Phát ban', 'Ngứa']);


-- 2.2. Thêm dữ liệu cho bảng doctors (5 bác sĩ thuộc các khoa khác nhau)
INSERT INTO doctors (full_name, department) VALUES
    ('BS. Lê Thẩm Dương', 'Khoa Nội tổng quát'),
    ('BS. Nguyễn Mạnh Hùng', 'Khoa Tim mạch'),
    ('BS. Trần Tuấn Anh', 'Khoa Thần kinh'),
    ('BS. Đỗ Kim Phúc', 'Khoa Tiêu hóa'),
    ('BS. Hoàng Thúy Hà', 'Khoa Da liễu');


-- 2.3. Thêm dữ liệu cho bảng appointments (10 cuộc hẹn lịch khám)
INSERT INTO appointments (patient_id, doctor_id, appointment_date, diagnosis, fee) VALUES
       (1, 1, '2026-05-01', 'Viêm họng cấp tính', 150000.00),
       (1, 2, '2026-05-10', 'Theo dõi rối loạn nhịp tim nhẹ', 300000.00),
       (2, 3, '2026-05-02', 'Thiếu máu não cục bộ nhẹ', 250000.00),
       (2, 1, '2026-05-12', 'Cảm cúm thông thường', 150000.00),
       (3, 4, '2026-05-03', 'Viêm loét dạ dày tá tràng', 200000.00),
       (3, 1, '2026-05-15', 'Suy nhược cơ thể', 150000.00),
       (4, 2, '2026-05-04', 'Huyết áp cao áp lực nhẹ', 300000.00),
       (4, 4, '2026-05-18', 'Trào ngược dạ dày thực quản', 200000.00),
       (5, 5, '2026-05-05', 'Dị ứng thời tiết', 180000.00),
       (5, 1, '2026-05-20', 'Kiểm tra sức khỏe định kỳ', 150000.00);


-- =============================================================================
-- 3. CÂU LỆNH TRUY VẤN KIỂM TRA DỮ LIỆU
-- =============================================================================
-- Thống kê lịch hẹn chi tiết: Tên bệnh nhân, Triệu chứng, Bác sĩ khám, Chẩn đoán và Chi phí
SELECT
    a.appointment_id AS "Mã lịch",
    p.full_name AS "Tên bệnh nhân",
    p.symptoms AS "Triệu chứng ban đầu",
    d.full_name AS "Bác sĩ phụ trách",
    d.department AS "Chuyên khoa",
    a.appointment_date AS "Ngày khám",
    a.diagnosis AS "Chẩn đoán bệnh",
    a.fee AS "Chi phí khám (VNĐ)"
FROM appointments a
         INNER JOIN patients p ON a.patient_id = p.patient_id
         INNER JOIN doctors d ON a.doctor_id = d.doctor_id
ORDER BY a.appointment_id;

-- HW
-- 2
 --a
    CREATE INDEX idx_patients_phone ON patients(phone);
 --b
    CREATE INDEX idx_patients_city ON patients USING hash(city);
 --c
    CREATE INDEX idx_patients_symtoms ON patients USING gin(symptoms);
 --d
    CREATE INDEX idx_appointments_fee ON appointments USING gist(fee);

-- 3
CREATE INDEX idx_appointments_date ON appointments(appointment_date);
CLUSTER appointments USING idx_appointments_date;

-- 4
 --a
CREATE VIEW v1 AS
SELECT p.full_name "Khách hàng", sum(a.fee) "Tổng phi khám"
FROM patients p
    JOIN appointments a
        ON p.patient_id = a.patient_id
GROUP BY p.patient_id
ORDER BY sum(a.fee) DESC
LIMIT 3;
SELECT * FROM v1;

 --b
 CREATE VIEW v2 AS
SELECT d.full_name "Bác sĩ", count(a.doctor_id) "Lượt khám"
FROM doctors d
JOIN appointments a on d.doctor_id = a.doctor_id
GROUP BY d.doctor_id
SELECT * FROM v2;

--5
CREATE VIEW v_patient_city AS
SELECT patient_id, full_name, city
FROM patients
WITH CHECK OPTION;

UPDATE v_patient_city
SET city = 'Thai Binh'
WHERE patient_id ='1';

SELECT * FROM v_patient_city WHERE patient_id = 1;
