import os
import json

class ConfigLoader:
    def __init__(self, config_file):
        self.config_file = config_file
        self.env_vars = {}
        self.config = {}

    def load_env_vars(self):
        for key, value in os.environ.items():
            self.env_vars[key] = value

    def load_config_file(self):
        with open(self.config_file, 'r') as f:
            self.config = json.load(f)

    def merge_config(self):
        for key, value in self.env_vars.items():
            if key in self.config:
                self.config[key] = value

    def get_config(self):
        return self.config

def main():
    config_loader = ConfigLoader('config.json')
    config_loader.load_env_vars()
    config_loader.load_config_file()
    config_loader.merge_config()
    config = config_loader.get_config()
    print(config)

class ConfigValidator:
    def __init__(self, config):
        self.config = config

    def validate(self):
        required_keys = ['DB_HOST', 'DB_USER', 'DB_PASSWORD', 'DB_NAME']
        for key in required_keys:
            if key not in self.config:
                raise ValueError(f"Missing required key: {key}")

def main2():
    config_loader = ConfigLoader('config.json')
    config_loader.load_env_vars()
    config_loader.load_config_file()
    config_loader.merge_config()
    config = config_loader.get_config()
    config_validator = ConfigValidator(config)
    config_validator.validate()

class ConfigUpdater:
    def __init__(self, config):
        self.config = config

    def update(self, key, value):
        self.config[key] = value

def main3():
    config_loader = ConfigLoader('config.json')
    config_loader.load_env_vars()
    config_loader.load_config_file()
    config_loader.merge_config()
    config = config_loader.get_config()
    config_updater = ConfigUpdater(config)
    config_updater.update('DB_HOST', 'localhost')
    print(config)

if __name__ == '__main__':
    main()
    main2()
    main3()