"""Shared path helpers for the course repository."""

from __future__ import annotations

from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parents[2]
DATA_DIR = REPO_ROOT / "data"
NOTEBOOKS_DIR = REPO_ROOT / "notebooks"
PROJECTS_DIR = REPO_ROOT / "projects"
REFERENCES_DIR = REPO_ROOT / "references"


def notebook_dir(name: str) -> Path:
    """Return a notebook directory, e.g. notebook_dir('02_knn')."""
    return NOTEBOOKS_DIR / name


def project_dir(name: str) -> Path:
    """Return a project directory, e.g. project_dir('06_pagerank')."""
    return PROJECTS_DIR / name


__all__ = [
    "REPO_ROOT",
    "DATA_DIR",
    "NOTEBOOKS_DIR",
    "PROJECTS_DIR",
    "REFERENCES_DIR",
    "notebook_dir",
    "project_dir",
]
