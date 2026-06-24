#!/usr/bin/env bash

# Create .devcontainer directory if it doesn't exist
mkdir -p .devcontainer

echo "=========================================="
echo "    Dev Container Configuration Wizard    "
echo "=========================================="
echo ""

# 1. Project Name
DIR_NAME=$(basename "$PWD")
read -p "Project Name [$DIR_NAME]: " PROJECT_NAME
PROJECT_NAME=${PROJECT_NAME:-$DIR_NAME}

# 2. Python Version
echo ""
read -p "Python Version (e.g. 3.10, 3.11) [Leave blank for default]: " PYTHON_VERSION

# 3. Formatter
echo ""
echo "Which Python formatter/linter do you prefer?"
echo "1) Ruff (Modern, fast, highly recommended)"
echo "2) Black & Flake8 (Classic)"
echo "3) None"
read -p "Selection [1]: " FORMATTER_CHOICE
FORMATTER_CHOICE=${FORMATTER_CHOICE:-1}

EXTENSIONS='"ms-python.python", "ms-toolsai.jupyter"'
SETTINGS='"python.defaultInterpreterPath": "/opt/conda/envs/base/bin/python"'

# Start generating environment.yml
cat <<EOF > environment.yml
name: base
channels:
  - conda-forge
  - defaults
dependencies:
  - pandas
  - sqlalchemy
  - scikit-learn
  - pyodbc
  - jupyterlab
EOF

if [ -n "$PYTHON_VERSION" ]; then
    echo "  - python=$PYTHON_VERSION" >> environment.yml
fi

if [ "$FORMATTER_CHOICE" == "1" ]; then
    EXTENSIONS="$EXTENSIONS, \"charliermarsh.ruff\""
    SETTINGS="$SETTINGS, \"python.formatting.provider\": \"none\", \"editor.formatOnSave\": true, \"[python]\": { \"editor.defaultFormatter\": \"charliermarsh.ruff\" }"
    echo "  - ruff" >> environment.yml
elif [ "$FORMATTER_CHOICE" == "2" ]; then
    EXTENSIONS="$EXTENSIONS, \"ms-python.black-formatter\", \"ms-python.flake8\""
    SETTINGS="$SETTINGS, \"python.formatting.provider\": \"none\", \"editor.formatOnSave\": true, \"[python]\": { \"editor.defaultFormatter\": \"ms-python.black-formatter\" }"
    echo "  - black" >> environment.yml
    echo "  - flake8" >> environment.yml
fi

# 4. Extra Python Packages
echo ""
read -p "Any extra Python packages to install via conda? (comma separated, e.g., numpy, matplotlib) [None]: " EXTRA_PACKAGES
if [ -n "$EXTRA_PACKAGES" ]; then
    # Split by comma and format for YAML
    IFS=',' read -ra ADDR <<< "$EXTRA_PACKAGES"
    for i in "${ADDR[@]}"; do
        # trim whitespace
        i=$(echo "$i" | xargs)
        echo "  - $i" >> environment.yml
    done
fi

# 5. Jupyter Lab Port
echo ""
read -p "What port should Jupyter Lab run on? [8888]: " JUPYTER_PORT
JUPYTER_PORT=${JUPYTER_PORT:-8888}

# 6. Extra VS Code Extensions
echo ""
read -p "Any extra VS Code extensions you want installed? (comma separated, e.g., eamodio.gitlens) [None]: " EXTRA_EXT
if [ -n "$EXTRA_EXT" ]; then
    # Split by comma and format for JSON array
    IFS=',' read -ra ADDR <<< "$EXTRA_EXT"
    for i in "${ADDR[@]}"; do
        # trim whitespace
        i=$(echo "$i" | xargs)
        EXTENSIONS="$EXTENSIONS, \"$i\""
    done
fi

cat <<EOF > .devcontainer/devcontainer.json
{
  "name": "$PROJECT_NAME",
  "build": {
    "dockerfile": "../Dockerfile",
    "context": ".."
  },
  "customizations": {
    "vscode": {
      "settings": {
        $SETTINGS
      },
      "extensions": [
        $EXTENSIONS
      ]
    }
  },
  "forwardPorts": [$JUPYTER_PORT],
  "portsAttributes": {
    "$JUPYTER_PORT": {
      "label": "Jupyter Lab",
      "onAutoForward": "notify"
    }
  },
  "postStartCommand": "jupyter lab --ip=0.0.0.0 --port=$JUPYTER_PORT --ServerApp.token='local-development' --allow-root --no-browser > /tmp/jupyter.log 2>&1 &"
}
EOF

echo ""
echo "✅ Successfully generated .devcontainer/devcontainer.json!"
echo "✅ Successfully updated environment.yml with your dependencies!"
echo "   You can now open this repository in VS Code and click 'Reopen in Container'."
echo "=========================================="
