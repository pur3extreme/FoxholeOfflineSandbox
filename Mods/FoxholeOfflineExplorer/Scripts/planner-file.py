"""Read Planner project JSON from a bounded ZIP/LZMA project; never extract paths."""
import json, lzma, sys, zipfile
from pathlib import Path
LIMIT=8*1024*1024

def read_project(path):
    path=Path(path)
    if path.stat().st_size>LIMIT: raise ValueError('Planner file exceeds 8 MiB')
    with zipfile.ZipFile(path) as archive:
        names=archive.namelist()
        name='project.lzma' if 'project.lzma' in names else 'project.json'
        if names.count(name)!=1: raise ValueError('Project is missing or duplicated')
        info=archive.getinfo(name)
        if info.file_size>LIMIT: raise ValueError('Project exceeds 8 MiB')
        payload=archive.read(name)
    if name.endswith('.lzma'):
        if len(payload)<13: raise ValueError('Incomplete LZMA header')
        expected=int.from_bytes(payload[5:13],'little')
        if expected!=0xffffffffffffffff:
            # Planner's LZMA-JS writes a known-size stream whose final range
            # coder bytes are rejected by liblzma's ALONE wrapper. Decode its
            # raw LZMA1 stream using the declared properties and exact length.
            if expected>LIMIT: raise ValueError('Compressed project exceeds 8 MiB')
            prop=payload[0];lc=prop%9;rest=prop//9;lp=rest%5;pb=rest//5
            dictionary=int.from_bytes(payload[1:5],'little')
            if prop>=225 or dictionary>64*1024*1024: raise ValueError('Invalid LZMA properties')
            decoder=lzma.LZMADecompressor(format=lzma.FORMAT_RAW,filters=[dict(id=lzma.FILTER_LZMA1,dict_size=max(4096,dictionary),lc=lc,lp=lp,pb=pb)])
            payload=decoder.decompress(payload[13:],max_length=expected)
            if len(payload)!=expected: raise ValueError('Incomplete compressed project')
        else:
            decoder=lzma.LZMADecompressor(format=lzma.FORMAT_ALONE,memlimit=64*1024*1024)
            payload=decoder.decompress(payload,max_length=LIMIT+1)
            if len(payload)>LIMIT or not decoder.eof: raise ValueError('Compressed project exceeds limit or is incomplete')
    result=json.loads(payload.decode('utf-8-sig'))
    if not isinstance(result,dict) or not isinstance(result.get('entities'),list): raise ValueError('Not a Planner project')
    return json.dumps(result,ensure_ascii=True,allow_nan=False).encode('utf-8')

if __name__=='__main__':
    try: Path(sys.argv[2]).write_bytes(read_project(sys.argv[1]))
    except Exception as error:
        Path(__file__).with_name('planner-import-error.txt').write_text(str(error),encoding='utf-8')
        sys.exit(1)
