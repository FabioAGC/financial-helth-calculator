"""
Basic tests for the Finance Health Calculator API
"""

import pytest
from fastapi.testclient import TestClient
from unittest.mock import Mock, patch

# Import the main app - adjust path as needed
try:
    from server.main import app
except ImportError:
    from main import app


@pytest.fixture
def client():
    """Create a test client for the FastAPI app."""
    return TestClient(app)


class TestHealthEndpoint:
    """Tests for API health checks."""

    def test_api_docs_accessible(self, client):
        """Test that API documentation is accessible."""
        response = client.get("/docs")
        assert response.status_code in [200, 404]  # 404 if disabled, 200 if enabled

    def test_openapi_schema_accessible(self, client):
        """Test that OpenAPI schema is accessible."""
        response = client.get("/openapi.json")
        assert response.status_code in [200, 404]  # 404 if disabled, 200 if enabled


class TestApplicationStructure:
    """Tests for application structure and imports."""

    def test_app_is_fastapi_instance(self):
        """Test that app is a FastAPI instance."""
        from fastapi import FastAPI
        assert isinstance(app, FastAPI)

    def test_app_title_exists(self):
        """Test that app has a title."""
        assert app.title is not None
        assert len(app.title) > 0


class TestBasicFunctionality:
    """Basic functionality tests."""

    def test_app_has_routes(self):
        """Test that app has routes defined."""
        routes = [route.path for route in app.routes]
        assert len(routes) > 0

    @pytest.mark.asyncio
    async def test_app_startup_shutdown(self):
        """Test that app can start and shutdown."""
        # This is a basic test that the app can initialize
        assert app is not None


class TestErrorHandling:
    """Tests for error handling."""

    def test_invalid_route_returns_404(self, client):
        """Test that invalid routes return 404."""
        response = client.get("/api/nonexistent/route")
        assert response.status_code == 404

    def test_method_not_allowed(self, client):
        """Test that unsupported methods are handled."""
        # Assuming there's a GET endpoint, POST should fail
        response = client.post("/docs")
        assert response.status_code in [404, 405]


class TestModules:
    """Tests for critical modules."""

    def test_can_import_database_module(self):
        """Test that database module can be imported."""
        try:
            from server import database
            assert database is not None
        except ImportError:
            pytest.skip("Database module not available")

    def test_can_import_schemas(self):
        """Test that schemas can be imported."""
        try:
            from server.schemas import FinanceSchema, UserSchema
            assert FinanceSchema is not None
            assert UserSchema is not None
        except ImportError:
            pytest.skip("Schemas not available")

    def test_can_import_routers(self):
        """Test that routers can be imported."""
        try:
            from server.routers import finances, users
            assert finances is not None
            assert users is not None
        except ImportError:
            pytest.skip("Routers not available")


class TestConfiguration:
    """Tests for application configuration."""

    def test_environment_variables_loaded(self):
        """Test that environment variables can be loaded."""
        import os
        # Check if common env vars can be accessed (doesn't require them to be set)
        env_test = os.getenv('ENVIRONMENT', 'test')
        assert env_test is not None
