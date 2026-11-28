from importlib.metadata import PackageNotFoundError, version

from .core import greet

__all__ = ["greet", "__version__"]

try:                                    # 버전은 pyproject.toml 한 곳에서만 관리
    __version__ = version("cc-hello")
except PackageNotFoundError:            # 설치하지 않고 소스에서 직접 실행할 때
    __version__ = "0.0.0+unknown"
