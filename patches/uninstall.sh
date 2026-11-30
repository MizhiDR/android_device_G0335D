echo $1
rootdirectory="$PWD"
# ---------------------------------

dirs="system/sepolicy device/qcom/sepolicy frameworks/base frameworks/av hardware/interfaces"

for dir in $dirs ; do
	cd $rootdirectory
	#cd $dir
	echo "Reverting $dir patches..."
	#git apply --reverse $rootdirectory/patches/$dir/*.patch
	repo sync $dir
	echo " "
done

# -----------------------------------
echo "Changing to build directory..."
cd $rootdirectory
