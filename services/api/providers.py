"""Typed seams for replaceable VisionAR computer-vision and AI providers."""

from dataclasses import dataclass
from typing import Any, Mapping, Optional, Protocol, Sequence


@dataclass(frozen=True)
class NormalizedBox:
    x: float
    y: float
    width: float
    height: float


@dataclass(frozen=True)
class LocalizedDetection:
    component_id: str
    label: str
    confidence: float
    box: NormalizedBox
    evidence: str


@dataclass(frozen=True)
class SegmentationResult:
    component_id: str
    mask_reference: str
    confidence: float


@dataclass(frozen=True)
class TrackedObject:
    component_id: str
    tracking_id: str
    box: NormalizedBox
    status: str


class ObjectDetectionProvider(Protocol):
    def detect(self, image_bytes: bytes, mime_type: str) -> Sequence[LocalizedDetection]: ...


class SegmentationProvider(Protocol):
    def segment(self, image_bytes: bytes, detections: Sequence[LocalizedDetection]) -> Sequence[SegmentationResult]: ...


class VisualTrackingProvider(Protocol):
    def update(self, frame_id: str, detections: Sequence[LocalizedDetection]) -> Sequence[TrackedObject]: ...


class ImageUnderstandingProvider(Protocol):
    def analyze(self, prompt: str, schema_name: str, schema: Mapping[str, Any], image_data_url: Optional[str] = None) -> Mapping[str, Any]: ...


class ComponentExplanationProvider(Protocol):
    def explain(self, component_name: str, question: str, evidence: str, language: str) -> Mapping[str, Any]: ...
