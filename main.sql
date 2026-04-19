CREATE TABLE EnvironmentVariables (
    id INT PRIMARY KEY,
    variable_name VARCHAR(255) NOT NULL,
    variable_value VARCHAR(255) NOT NULL
);

CREATE TABLE Configurations (
    id INT PRIMARY KEY,
    config_name VARCHAR(255) NOT NULL,
    env_variable_id INT,
    FOREIGN KEY (env_variable_id) REFERENCES EnvironmentVariables(id)
);

CREATE TABLE LoadedConfigurations (
    id INT PRIMARY KEY,
    config_id INT NOT NULL,
    load_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (config_id) REFERENCES Configurations(id)
);

CREATE PROCEDURE LoadEnvironmentVariables()
BEGIN
    INSERT INTO EnvironmentVariables (id, variable_name, variable_value)
    VALUES (1, 'DATABASE_URL', 'localhost:5432'),
           (2, 'API_KEY', 'my_api_key'),
           (3, 'SERVER_PORT', '8080');
END;

CREATE PROCEDURE LoadConfigurations()
BEGIN
    INSERT INTO Configurations (id, config_name, env_variable_id)
    VALUES (1, 'dev_config', 1),
           (2, 'prod_config', 2),
           (3, 'test_config', 3);
END;

CREATE TRIGGER LoadConfigAfterInsert
AFTER INSERT ON Configurations
FOR EACH ROW
BEGIN
    INSERT INTO LoadedConfigurations (config_id)
    VALUES (NEW.id);
END;

CREATE FUNCTION GetEnvironmentVariable(p_variable_name VARCHAR(255))
RETURNS VARCHAR(255)
BEGIN
    DECLARE variable_value VARCHAR(255);
    SELECT variable_value INTO variable_value
    FROM EnvironmentVariables
    WHERE variable_name = p_variable_name;
    RETURN variable_value;
END;

CREATE FUNCTION GetLoadedConfigurations()
RETURNS TABLE
BEGIN
    RETURN QUERY
    SELECT c.config_name, lc.load_time
    FROM Configurations c
    JOIN LoadedConfigurations lc ON c.id = lc.config_id;
END;

CREATE INDEX idx_env_variable_name ON EnvironmentVariables (variable_name);
CREATE INDEX idx_config_name ON Configurations (config_name);
CREATE INDEX idx_loaded_config_id ON LoadedConfigurations (config_id);

CALL LoadEnvironmentVariables();
CALL LoadConfigurations();

SELECT * FROM EnvironmentVariables;
SELECT * FROM Configurations;
SELECT * FROM LoadedConfigurations;

SELECT GetEnvironmentVariable('DATABASE_URL');
SELECT * FROM GetLoadedConfigurations();