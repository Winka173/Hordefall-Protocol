// Compare two 30 Hz sample streams. Frame 0 ends at t=1/30s.
const fs=require('node:fs')
const [before,after]=process.argv.slice(2).map(f=>fs.readFileSync(f,'utf8').trim().split(/\r?\n/).slice(1).map(row=>row.split(',').map(Number)))
for (const [name,start,end] of [["impact",234,242],["camera return",380,432],["controls",433,444]]) {
  const read=rows=>{
    const region=rows.slice(start,end+1)
    const peak=region.reduce((r,s)=>s[2]>r[2]?s:r)
    return {peakFrame:peak[0],peakMAD:+peak[2].toFixed(3),meanMAD:+(region.reduce((s,r)=>s+r[2],0)/region.length).toFixed(3),peakY:+Math.max(...region.map(r=>r[1])).toFixed(3)}
  }
  console.log(name,start,end,JSON.stringify(read(before)),JSON.stringify(read(after)))
}
