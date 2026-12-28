from fastapi import APIRouter, HTTPException
from app.services.synthesizer import RTLSynthesizer, SynthesizeRequest, SynthesizeResponse

router = APIRouter(prefix="/v1/rtl", tags=["RTL Resource & Area Estimates"])

@router.post("/synthesize", response_model=SynthesizeResponse, summary="Estimate RTL resources and reference area")
async def synthesize_rtl(request: SynthesizeRequest):
    """
    Estimates Verilog RTL resources using syntax heuristics; this is not a synthesis run.
    The estimate includes:
    - Approximate standard-cell counts (D-Flip-Flops, Full Adders, MUXes, Logic Gates)
    - Estimated FPGA LUT utilization
    - Silicon Area in micrometers squared (um²) using SkyWater 130nm standard cells
    - Heuristic critical-path delay (ns) and maximum frequency (Fmax in MHz)
    """
    if not request.code or not request.code.strip():
        raise HTTPException(status_code=400, detail="Source code cannot be empty.")

    synth = RTLSynthesizer(code=request.code, target=request.target)
    return synth.synthesize()
