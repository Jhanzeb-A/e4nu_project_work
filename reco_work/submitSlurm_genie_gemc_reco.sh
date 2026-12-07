#!/bin/bash

for ((i = 0; i < 1000; i++)); do

  slurmSubScriptFName="slurm_genie_gemc_reco_${i}.sh"
  dirName="dir_${i}"

  mkdir -p "${dirName}"
  cd "${dirName}"

  cat > "${slurmSubScriptFName}" <<EOF
#!/bin/bash
#SBATCH --job-name=genie_gemc_reco_${i}
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --mem-per-cpu=2048M
#SBATCH --gres=disk:5G
#SBATCH --partition=production
#SBATCH --account=clas12
#SBATCH --time=24:00:00
#SBATCH --output=/farm_out/jahmed/genie_local/reco/slurm_${i}.out
#SBATCH --error=/farm_out/jahmed/genie_local/reco/slurm_${i}.err

module use /cvmfs/oasis.opensciencegrid.org/jlab/hallb/clas12/sw/modulefiles
module load clas12
module switch coatjava/10.0.7


YAML=/lustre24/expphy/volatile/clas12/jahmed/genie_local/cards/rgm_fall2021-ai_6Gev.yaml
inFile=/lustre24/expphy/volatile/clas12/jahmed/genie_local/gemc/bulk4/dir_${i}/gemc_genie_OutFile.hipo
outFile=reco_gemc_genie_OutFile.hipo

echo "Job index: ${i}"
echo "Host: \$(hostname)"
echo "Start time: \$(date)"
echo "COATJAVA: \$COATJAVA"
recon-util -y "\$YAML" -i "\$inFile" -o "\$outFile"
echo "End time: \$(date)"

touch reco_success.txt

EOF

  sbatch $slurmSubScriptFName
  cd ..
done
