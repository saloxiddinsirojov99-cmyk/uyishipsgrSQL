--insert uchun trigger 
CREATE TABLE users3 (
    id SERIAL PRIMARY KEY,
    username VARCHAR(50) UNIQUE NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
CREATE OR REPLACE FUNCTION insert_user_trigger()
RETURNS TRIGGER AS $$
BEGIN
    RAISE NOTICE 'yangi user qoshildi: %', NEW.id;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER user_insert
AFTER INSERT ON users3
FOR EACH ROW
EXECUTE FUNCTION insert_user_trigger();
INSERT INTO users3 (username, email) VALUES ('alice', 'alice@gmail.com');
---yosh manfiy bolmasligi 
CREATE TABLE persons (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    age INT NOT NULL
);
CREATE OR REPLACE FUNCTION age_trigger()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.age < 0 THEN
        RAISE EXCEPTION 'Yosh manfiy bolmasligi kerak: %', NEW.age;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;
CREATE TRIGGER check_age
BEFORE INSERT OR UPDATE ON persons
FOR EACH ROW
EXECUTE FUNCTION age_trigger();
INSERT INTO persons (name, age) VALUES ('Bob', -5);
--update_at avtomatik to'lishi
ALTER TABLE users3 ADD COLUMN updated_at TIMESTAMP;
CREATE OR REPLACE FUNCTION set_time_update()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;
CREATE Trigger trg_update_at
BEFORE UPDATE ON users3
FOR EACH ROW
EXECUTE FUNCTION set_time_update();
UPDATE users3 SET username = 'alice_updated' WHERE id = 1;
select * from users3;
--delete bo'lganda log yozish
CREATE TABLE delete_logs (
    id SERIAL PRIMARY KEY,
    user_id INT,
    deleted_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);  
CREATE OR REPLACE FUNCTION log_delete_trigger()
RETURNS TRIGGER AS $$   
BEGIN
    INSERT INTO delete_logs (user_id) VALUES (OLD.id);
    RETURN OLD;
END;
$$ LANGUAGE plpgsql;
CREATE TRIGGER user_delete
AFTER DELETE ON users3
FOR EACH ROW
EXECUTE FUNCTION log_delete_trigger();
DELETE FROM users3 WHERE id = 2;
SELECT * FROM delete_logs;