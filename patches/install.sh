echo $1
rootdirectory="$PWD"
# ---------------------------------

dirs="system/sepolicy device/qcom/sepolicy frameworks/base frameworks/av hardware/interfaces"

for dir in $dirs ; do
	cd $rootdirectory
	cd $dir
	echo "Applying $dir patches..."
	#git apply $rootdirectory/patches/$dir/*.patch
	git am $rootdirectory/patches/$dir/*.patch
	echo " "
done

# -----------------------------------
echo "Changing to build directory..."
cd $rootdirectory
