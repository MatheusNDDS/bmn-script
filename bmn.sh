#!/usr/bin/env bash
### Core functions ###
bmn_data(){
#------------------------------------------------------
## Cook Script Commands ##
#Generate commands without conflict with another shells using a “-*” pattern
	declare -Ag cs
	#Linux standard replacements
	cs['r']="sudo"
	cs['chm']="chmod"
	cs['cho']="chown"
	cs['cp']="cp -r"
	cs['rm']="sfm -r"
	cs['rmd']="sfm -rd"
	cs['mv']="mv"
	cs['mk']="sfm -f"
	cs['mkd']="sfm -d"
	cs['elf']="chmod 755"
	cs['cat']="sfm -c"
	cs['prt']="echo -e"
	cs['pwd']="pwd"
	cs['src']="sfm -rc"
	#BMN Tools
	cs['out']="output"
	cs['init']="bmn_init"
	cs['pkgi']="pkg_install"
	cs['bmi']="bmn -i"
	#BMN Register
	cs['rg']="bmr -rg"
	cs['srg']="bmr -srg"
	cs['srgt']="bmr -srgt"
	cs['drm']="bmr -rm"
	cs['ed']="bmr -ed"
	cs['sub']="bmr -sub"
	cs['ail']="bmr -ail"
	cs['ril']="bmr -ril"
	cs['do']=" bmr -o"
	cs['gl']="bmr -gl"
	cs['glf']="bmr -glf"
	cs['gd']="bmr -gd"
	#Shortcuts
	cs['dl']="wget"
	cs['pnl']="echo -e \n"
	cs['gitc']="git clone"
	cs['add_ppa']="add-apt-repository"
	cs['flatpak_remote']="flatpak remote-add --if-not-exists"
	cs['fp_overide']="flatpak override"
	#Bundles text utilities
	cs['header']="output -bH"
	cs['alert']="bmr -a @\$1"
	cs['error']="bmr -e @\$1"
	cs['mode']="bmr -gd @\${1}_mode"
	#Permission manager
	cs['own']="$set_owner" #set dirs owner to current user
	cs['fown']="$set_owner_forced" #force $set_owner in entire $HOME (slow)
	#Package Manager Abstraction
	cs['pmi']="pma -iy"
	cs['pmr']="pma -ry"
	cs['pml']="pma -l"
	cs['pms']="pma -s"
	cs['pmu']="pma -uy"
	#BMN TUI Tolkit
	cs['btk']="dialog \${btk_props[@]}"

	## Directories ##
	#Common
	bin="/usr/bin"
	rsr="/usr/share" #root share
	rlc="/usr/local" #root local
	hsr="$h/.local/share" #home share
	hlc="$h/.local" #home local
	cfg="$h/.config"
	rapp="$rsr/applications"
	happ="$hsr/applications"
	etc="/etc"
	dev="/dev"
	mdi="/media"
	mnt="/mnt"
	tmp="/tmp"
	sus="/etc/sudoers"
	xss="$rsr/xsessions"
	wss="$rsr/wayland-sessions"
	xdga="/etc/xdg/autostart"
	skel="$etc/skel"
	#Redirect points
	d0="/dev/0"
	dnull="/dev/null"
	tmpf="/tmp/$$" #generate a unique temporary file

## Command variables (Legacy) ##
	r="sudo"
	ir=""
	chm="$ir chmod"
	cho="$ir chown"
	cp="$ir cp -r"
	rm="sfm -r"
	rmd="sfm -rd"
	mv="$ir mv"
	mk="sfm -f"
	mkd="sfm -d"
	elf="$ir chmod 755"
	cat="sfm -c"
	prt="echo -e"
	dl="$ir wget"
	gitc="$ir git clone"
	bmi="$ir bmn -i"
	add_ppa="$ir add-apt-repository"
	flatpak_remote="flatpak remote-add --if-not-exists"
	fp_overide="s$r flatpak override"
	pnl="printf \n"
	pwd="$ir pwd"
	pkgi="pkg_install"
	header="output -bH"
	src="sfm -rc"

	#Bundle Utilities
	alert="bmr -a @$1"
	error="bmr -e @$1"
#--------------------------------------------------------

## Script Variables : Change this variables brokes bundle execution ##
	#References
	name="bmn"
	name_upper="$($prt $name|tr [:lower:] [:upper:])"
	script=./${name}.sh
	file_format="tar"
	pkg_flag="null"
	args=($*)
	cmd="$1"
	rex="$r bash recipe"
	editor="nano"
	deps="wget $ir $editor shc dialog"
	script_src="https://github.com/MatheusNDDS/${name}-script/raw/main/${name}.sh"
	sfm_verbose=0 #Enable verbose log for SFM
	bkc=@
	date_f=('§' '%d-%m-%Y,%H:%M')
	verbose_mode=0
	patch_mode=0
   
   #Modifier flags
	[[ ${args[0]} = '-v' || ${args[0]} = "--verbose" ]] && verbose_mode=1 && args=(${args[@]:1})
	[[ ${args[0]} = '-p' || ${args[0]} = "--patch" ]] && patch_mode=1 && args=(${args[@]:1})
	[[ ${args[0]} = '-r' || ${args[0]} = "--revert" ]] && rm_mode=1 && args=(${args[@]:1})
   
   #Dialog style
	btk_props=(
		--stdout --cursor-off-label --beep --keep-tite --no-collapse
		--ok-label "✓"
		--yes-label "✓"
		--cancel-label "←"
		--no-label "x"
		--exit-label "x"
		--help-label "?"
		--extra-label "+"
	)

	#Work Directories
	pdir="/etc/$name"
	cfg_file="$pdir/cfg"
	init_file="$pdir/init"
	lsh_init="$pdir/.lshrc"
	cmd_srcd="/bin"
	bmr_db="$pdir/.globaldb"

	#Flatpak Configuration
	flathub="flathub https://flathub.org/repo/flathub.flatpakrepo"
	fp_mode="--system"
	fp_remote="flathub"

	#External Data Import ##
	$src $cfg_file
	$src /etc/os-release
	release=($($cat $pdir/release))
	repo=$(bconfig -read repo)
	lc_repo=$(bconfig -read lc_repo)
	pm=$(bconfig -read pm)
	u=$(bconfig -read user_name)
	h=$(bconfig -read user_home)
	[[ -d $pdir/repo && $lc_repo = 0 ]] && lc_repo=$pdir/repo

	#Configure pm,u,h variables
	detect_user_props

	#Directories and commands that use data from detect_user_props()
	lc_dir="$h/.$name"
	bnd_dir="$h/.$name/bundles"
	hsr="$h/.local/share"
	hlc="$h/.local"
	cfg="$h/.config"
	happ="$hsr/applications/"
	set_owner="$cho -R $u:$u"
	set_owner_forced="$set_owner $(echo $h/.* $h/* | sed s/$(echo $lc_dir | sed s/'\/'/'\\\/'/g)//) &> $dnull"
	cs['own']="$set_owner"
	cs['fown']="$set_owner_forced"
}
bmn_init(){
	btest -master || return 1
	[[ -z $1 ]] && exec bmn -h
	sfm -d $lc_dir $bnd_dir && $cho -R root:root $lc_dir &> $dnull #auto generate ~/.bmn directories
## Download a bundle file and install
	if [[ ${args[0]} = '-i' || ${args[0]} = '--install' ]]
	then
		btest -env -data -root || return 1
		query_bnd -srU
		for i in ${args[@]:1}
		do
			bnd_parser $i
			if [[ " ${release[@]} " = *" $bndf "* ]] #checks if the bundle exists in the repository release.
			then
				output -hT "Configuring “$bnd_name$(bnd_parser -pbf)”"
				sfm -r $bnd_dir/$bnd_name
				cd $bnd_dir/
				download $bnd_name 0 || return 1
				unpack $bnd_name  || return 1
				cook $bnd_name ${bnd_flags[@]}
				sfm -r $bnd_dir/$bnd_name
			else
				output -a $name "“$bnd_name” bundle not found in repository"
				output -d i "Maybe the relese file has outdated, try “$name -rU”."
			fi
		done

## Install a local bundle file
	elif [[ ${args[0]} = '-li' || ${args[0]} = '--lc-install' && ! -z "${args[@]:1}" ]]
	then
		btest -env -data -root || return 1
		bnd_ignore=()
		output -hT "Importing bundles"
		for i in ${args[@]:1}
		do
			if [[ $i = *"$file_format" ]]
			then
				bnd_parser $i
				if [ -f $bndf ]
				then
					output -p $name "Importing “$bnd_name”"
					$cp $bndf $bnd_dir/ || return 1
				else
					output -a $name "File “$i” does not exists"
					bnd_ignore+=($i)
				fi
			else
				output -a $name "“$file_format” file not especified"
				bnd_ignore+=($i)
			fi
		done
		for i in ${args[@]:1}
		do
			if [[ ${bnd_ignore[*]} != *"$i"* ]]
			then
				bnd_parser $i
				output -hT "Configuring “$bnd_name$(bnd_parser -pbf)”"
				sfm -r $bnd_dir/$bnd_name
				cd $bnd_dir/
				unpack $bnd_name || return 1
				cook $bnd_name ${bnd_flags[@]}
				sfm -r $bnd_dir/$bnd_name
			fi
		done

## Install a local bundle directory
	elif [[ ${args[0]} = '-di' || ${args[0]} = '--dir-install' && ! -z "${args[@]:1}" ]]
	then
		btest -env -data -root || return 1
		bnd_ignore=()
		output -hT "Importing dir bundles"
		for i in ${args[@]:1}
		do
			bnd_parser $i
			if [ -d $bndf ]
			then
				output -p $name "Importing “$bnd_name”"
				$cp $bndf $bnd_dir/ || return 1
				output -l "files" $(ls $bnd_dir/$bnd_name/)
			else
				output -a $name "Directory “$bnd_name” does not exists"
				bnd_ignore+=($i)
			fi
		done
		for i in ${args[@]:1}
		do
			if [[ ${bnd_ignore[*]} != *"$i"* ]]
			then
				bnd_parser $i
				output -hT "Configuring “$bnd_name$(bnd_parser -pbf)”"
				cd $bnd_dir/
				cook $bnd_name ${bnd_flags[@]}
				sfm -r $bnd_dir/$bnd_name
			fi
		done

## Package manager update trigger variants
	elif [[ ${args[0]} = "-iu" ]]
	then
		pm_update=1
		bmn_init -i ${args[@]:1}
	elif [[ ${args[0]} = "-liu" ]]
	then
		pm_update=1
		bmn_init -li ${args[@]:1}
	elif [[ ${args[0]} = "-diu" ]]
	then
		pm_update=1
		bmn_init -di ${args[@]:1}

## Other program options
	elif [[ ${args[0]} = '-e' || ${args[0]} = '--enable-extras' ]]
	then
		enable_extras $*
	elif [[ ${args[0]} = '-bdl' || ${args[0]} = '--bnd-dowload' ]]
	then
		for dbnd in ${args[@]:1}
		do
			download $dbnd 1
		done
	elif [[ ${args[0]} = '-bp' || ${args[0]} = '--bnd-pack' ]]
	then
		for i in ${args[@]:1}
		do
			bnd_pack $i
		done
	elif [[ ${args[0]} = '-s' || ${args[0]} = '--setup' ]]
	then
		setup ${args[@]:1}
	elif [[ ${args[0]} = '-rc' || ${args[0]} = '--read-config' ]]
	then
		bconfig -read ${args[@]:1}
	elif [[ ${args[0]} = '-lc' || ${args[0]} = '--list-config' ]]
	then
		bconfig -list ${args[@]:1}
	elif [[ ${args[0]} = '-sc' || ${args[0]} = '--set-config' ]]
	then
		bconfig -set ${args[@]:1}
	elif [[ ${args[0]} = '-ss' || ${args[0]} = '--simple-setup' ]]
	then
		bmn_update $script
	elif [[ ${args[0]} = '-U' || ${args[0]} = "--$name-update" ]]
	then
		bmn_update $2
	elif [[ ${args[0]} = '-rU' || ${args[0]} = '--repo-update' ]]
	then
		query_bnd ${args[0]}
	elif [[ ${args[0]} = '-l' || ${args[0]} = '--list-bnds' ]]
	then
		query_bnd ${args[@]:1}
	elif [[ ${args[0]} = '-p' || ${args[0]} = '--properties' ]]
	then
		output 0
		output 1
	elif [[ ! -z $2 && ${args[0]} = '-bd' || ${args[0]} = '--bnd-data' ]]
	then
		bnd_parser $2
		output 3
	elif [[ ! -z $2 && ${args[0]} = '-rl' ]]
	then
		[[ "${args[1]}"  = "db="* ]] && bmr_db=$($prt ${args[1]} | sed "s/db=//" ) && unset args[1]
		bmr -glf ${args[@]:1}
	elif [[ ! -z $2 && ${args[0]} = '-rd' ]]
	then
		[[ "${args[1]}"  = "db="* ]] && bmr_db=$($prt ${args[1]} | sed "s/db=//" ) && unset args[1]
		bmr -gd ${args[@]:1}
	elif [[ ! -z $2 && ${args[0]} = '-rg' ]]
	then
		btest -env -root || return 1
		[[ "${args[1]}"  = "db="* ]] && bmr_db=$($prt ${args[1]} | sed "s/db=//" ) && unset args[1]
		bmr ${args[@]:1}
	elif [[ ${args[0]} = '-h' || ${args[0]} = '--help' ]]
	then
        btest -master || return 1
        output 0
        output 2
	elif [[ ${args[0]} = '-ph' ]]
	then
		output 0
		output 1
		output 2
	elif [[ ${args[0]} = '-c' || ${args[0]} = '--clean' ]]
	then
		btest -env -root || return 1
		bmn_invbnds="$(ls $bnd_dir/)"
		if [[ ! -z "$bmn_invbnd" ]]
		then
			output -p $name "Cleaning invalid bundles residues"
			output -l "bnds" $bmn_invbnds
			sfm -r $bnd_dir/*
		else
			output -s $name "No invalid b bundles found"
		fi
	elif [[ ${args[0]} = '-api' ]]
	then
		btest -env -data -api=${args[1]} || return 1
		if [[ ${args[1]} = 'bmr' ]]
		then
			[[ "${args[2]}"  = "db="* ]] && bmr_db=$($prt ${args[2]} | sed "s/db=//" ) && unset args[2]
			bmr ${args[@]:2}
		else
			${args[1]} ${args[@]:2}
		fi
	elif [[ ${args[0]} = '-sh' || "${args[0]}" = '--live-shell' ]]
	then
		live_shell
	fi
}

### Program Functions ###
## Utilities
output(){
out_a=($*)
	test_args=(1 2 3 4)
	declare -A t
	[[ $1 = 0 ]] && t[0]="\033[01;36m-=/Automation Bundles Manager/=-\033[00m \n~ MatheusNDDS : https://github.com/MatheusNDDS\n"
	[[ $1 = 1 ]] && t[1]="\033[01;33m[Properties]\033[00m\n User: $u\n Home: $h\n PkgM: $pm\n Repo: $repo"
	[[ $1 = 2 ]] && t[2]="\033[01;33m[Commands]\033[00m
$(output -t "Bundles managment")
  --install -i : Install bundles from repository, use “-iu” to update $pm packages during installation.
  --lc-install -li : Install bundles from $file_format file path, use “-liu” to update $pm packages during installation.
  --dir-install -di : Install bundles from unpacked dir path, use “-diu” to update $pm packages during installation.
  --bundle-download -bdl : Download bundles from repository.
  --list-bnds -l : List or search for bundles in repo file.
  --repo-update -rU : Update repository release file, use this regularly.
  --clean -c : Clean invalid bundles residues.

$(output -t "Behavior Flags")
 Flags that are used in bundle install instructions.
 Syntax: $name $(output -m "-p") -i bundle ...
  --patch -p : Only patch file systems and run the recipe script, ignores packages parse and install.
  --verbose -v : Show more execution information.

$(output -t "Script tools")
  --$name-update -U : Update $name script from Repo source or local script.
  --list-config -lc : List all avaliable configurations.
  --read-config -rc : Read configuration data.
  --set-config -sc : Change a configuration value.
  --bnd-pack, -bp : Pack a bundle from a directory.
  --live-shell -sh : Run live shell for testing $name functions.
  --properties -p : Prints the user information that $name uses.

$(output -t "BMN Register commands")
 Use “db=yourdbfile” in second argument to change database file.
  -rl : Read a Line.
  -rd : Read a line data only.
  -rg : Register and alter a line or use other BMR functions.

\033[01;33m[Api Functions]\033[00m
 Some useful functions commands used in $name_upper that cam be acessible for every shell script language.
 Syntax: $name -api “function”.

\033[01m  output :\033[00m The function used to format text in $name_upper and Recipe Srcipts. Use “output -h” for help.
\033[01m  pma :\033[00m The Package Manager Abstractor, a simple and extensible program for abstract package management across some Linux distros.  Use “pma -h” for help.
\033[01m  bmr :\033[00m The $name_upper Register, provide a simple text based database. Use “bmr -h” for help.

 --help -h : Print help text."

	[[ $1 = 3 ]] && t[3]="bndp_a=(${bndp_a[*]})\nbndf=$bndf\nbnd_raw_name=$bnd_raw_name\nbnd_pre_name=(${bnd_pre_name[*]})\nbnd_name=$bnd_name\nbnd_pre_flags=(${bnd_pre_flags[*]})\nflags=(${bnd_flags[*]})"
	[[ $1 = '-h' ]] && t['-h']="$(output -T "$name_upper Output Formatter")\n\n$(output -t "Titles")\n -hT : High Normal.\n -ahT : High Alert.\n -shT : High Sucess.\n -ehT : High Error.\n -T : Low Title.\n\n$(output -t "Dialogs")\n -d : Normal.\n -l : List.\n -p : Process.\n -t : Task.\n -a : Alert.\n -s : Sucess.\n -e : Error."
	[[ $1 = '-p' ]] && t['-p']="\033[01;35m |$2|: -=- $([[ ! -z $3 ]] && $prt "$*" | sed "s/$1 $2//") -=-\033[00m" #Process
	[[ $1 = '-l' ]] && t['-l']="\033[01m  $2: [ $($prt $([[ ! -z $3 ]] && $prt "$*" | sed "s/$1 $2//")|tr ' ' ', ') ]\033[00m " #items list
	[[ $1 = '-hT' ]] &&  t['-hT']="\n\033[01;36m******** [ ${out_a[*]:1} ] ********\033[00m\n" #High Title
	[[ $1 = '-bhT' ]] &&  t['-bhT']="\n\033[01;36m-=-=-=-=-=-=-=-=- [ ${out_a[*]:1} ] -=-=-=-=-=-=-=-=-\033[00m" #High Title for bundles recipe
	[[ $1 = '-ahT' ]] &&  t['-ahT']="\033[01;33m******** // ${out_a[*]:1} // ********\033[00m" #Alert High Title
	[[ $1 = '-shT' ]] &&  t['-shT']="\033[01;32m******** ( ${out_a[*]:1} ) ********\033[00m" #Sucess High Title
	[[ $1 = '-ehT' ]] &&  t['-ehT']="\033[01;31m *#*#*#*# { $( echo "${out_a[*]:1}") } #*#*#*#*\033[00m" #Error High Title
	[[ $1 = '-bH' ]] &&  t['-bH']="\033[01;36m ### $([[ ! -z $3 ]] && $prt "$*" | sed "s/$1 $2//") ###\n ~ $2 ~\033[00m\n" #Bundle Header
	[[ $1 = '-T' ]] &&  t['-T']="\n\033[01;36m ## ${out_a[*]:1} ##\033[00m\n" #Title
	[[ $1 = '-t' ]] &&  t['-t']="\033[01m • ${out_a[*]:1}\033[00m" #subtitle
	[[ $1 = '-at' ]] &&  t['-at']="\033[01;33m** ${out_a[*]:1}\033[00m" #Alert subtitle
	[[ $1 = '-et' ]] &&  t['-et']="\033[01;31m** ${out_a[*]:1}\033[00m" #Error subtitle
	[[ $1 = '-m' ]] &&  t['-m']="\033[01;36m${out_a[*]:1}\033[00m" #Marker
	[[ $1 = '-d' || $1 = '-qi' ]] &&  t['-d']="\033[01m  [$2]: $([[ ! -z $3 ]] && $prt "$*" | sed "s/$1 $2//")\033[00m" #Dialog, bmr Data
	[[ $1 = '-e' || $1 = '-qi' ]] &&  t['-e']="\033[01;31m  {$2}: >>$([[ ! -z $3 ]] && $prt "$*" | sed "s/$1 $2//") <<\033[00m" #Error Dialog
	[[ $1 = '-s' || $1 = '-qi' ]] &&  t['-s']="\033[01;32m  ($2): $([[ ! -z $3 ]] && $prt "$*" | sed "s/$1 $2//")\033[00m" #Sucess Dialog
	[[ $1 = '-a' || $1 = '-qi' ]] &&  t['-a']="\033[01;33m  /$2\: >>$([[ ! -z $3 ]] && $prt "$*" | sed "s/$1 $2//") <<\033[00m" #Alert Dialog


	if [[ "$1" != "-qi" ]]
	then
		$prt "${t[$1]}"
	else
		$prt "${!t[@]}"
	fi
}
pma(){
pma_a=($*)

### Database ###
	declare -A pm_i pm_r pm_l pm_s pm_u pm_g
	pkgs="${pma_a[*]:1}"

##apt##
	pm_i[apt]="install"
	pm_r[apt]="remove"
	pm_l[apt]="list --installed"
	pm_s[apt]="search"
	pm_u[apt]="update"
	pm_g[apt]="upgrade"
##nix##
	pm_i['nix-env']="-iA"
	pm_r['nix-env']="-e"
	pm_l['nix-env']="--qwery --installed"
	pm_s['nix-env']="--qwery --avaliable"
	pm_u['nix-env']="--upgrade"
	pm_g['nix-env']=0
##pacman##
	pm_i[pacman]="-S"
	pm_r[pacman]="-Rs"
	pm_l[pacman]="-Qs"
	pm_s[pacman]="-Ss"
	pm_u[pacman]="-Syu"
	pm_g[pacman]=0
##apk##
	pm_i[apk]="add"
	pm_r[apk]="del"
	pm_l[apk]="info"
	pm_s[apk]=@
	pm_u[apk]=@
	pm_g[apk]=@
##dnf##
	pm_i[dnf]=@
	pm_r[dnf]=@
	pm_l[dnf]=@
	pm_s[dnf]=@
	pm_u[dnf]=@
	pm_g[dnf]=0
##apx##
	pm_i[apx]=@
	pm_r[apx]=@
	pm_l[apx]=@
	pm_s[apx]=@
	pm_u[apx]=@
	pm_g[apx]=@
	
	#Command yes implementation
	[[ $1 = *'y' ]] && pm_yes='-y' && pma_a[0]="$($prt ${pma_a[0]}|tr -d 'y')"
	[[ ${pma_a[-1]} = '-y' ]] && pm_yes='-y' && unset pma_a[-1]
	
	#command builder
	case "${pma_a[0]}" in
	'-h')
		$prt "$(output -T "$name_upper Package Manager Abstractor")\n$(output -d "suported" ${!pm_l[@]})\n\n$(output -t "Commands")\n  -i : Install package.\n  -r : Remove package.\n  -l : List instaled.\n  -s : Search in repository.\n\n$(output -t "“yes” command support")\n  Standard: “pma -i pkgs... \033[01;36m-y\033[00m”.\n  In-argument: “pma -i\033[01;36my\033[00m pkgs...”"
	;;
	'-qpm')
		bin_dirs=($(echo $PATH | tr ':' ' '))
		for dir in ${bin_dirs[@]}
		do
			bin_list+=($(ls $dir/))
		done
		for pmc in ${!pm_l[@]}
		do
			if [[ "${bin_list[@]}" = *"$pmc "* ]]
			then
				pm_detected=$pmc
			fi
		done
	;;
	'-i')
		[[ -z "${pm_i[$pm]}" ]] && return 1 || [[ "${pm_i[$pm]}" = "@" ]] && pm_target='apt' || pm_target=$pm
		$r $pm ${pm_i[$pm_target]} $pkgs $pm_yes
	;;
	'-r')
		[[ -z "${pm_r[$pm]}" ]] && return 1 || [[ "${pm_r[$pm]}" = "@" ]] && pm_target='apt' || pm_target=$pm
		$r $pm ${pm_r[$pm_target]} $pkgs $pm_yes
	;;
	'-l')
		[[ -z "${pm_l[$pm]}" ]] && return 1 || [[ "${pm_l[$pm]}" = "@" ]] && pm_target='apt' || pm_target=$pm
		$r $pm ${pm_l[$pm_target]}
	;;
	'-s')
		[[ -z "${pm_s[$pm]}" ]] && return 1 || [[ "${pm_s[$pm]}" = "@" ]] && pm_target='apt' || pm_target=$pm
		$r $pm ${pm_s[$pm_target]} $pkgs
	;;
	'-u')
		[[ -z "${pm_u[$pm]}" ]] && return 1 || [[ "${pm_u[$pm]}" = "@" ]] && pm_target='apt' || pm_target=$pm
		$r $pm ${pm_u[$pm_target]} $pm_yes
		[[ -z ${pm_g[$pm_target]} || ${pm_g[$pm_target]} != 0 ]] && $r $pm ${pm_g[$pm_target]} $pm_yes
	;;
	*)
		$pm ${pma_a[@]:0}
	;;
	esac
}
sfm(){
sfm_a=($*)
	sysdbl=(/ $pdir $pdir/*);for bldir in ${sysdbl[@]};do sysdbl+="$bldir/ ";done
	btest -master && sysdbl=( 'UNRESTR' )
	btest -master && smf_verbose=0 || sfm_verbose=1
	rootfs_dirs=(/*)
	rootfs_dirs2=($(for bldir in ${rootfs_dirs[@]};do $prt "$bldir/ ";done))
	rootfs_dirs3=($($prt ${rootfs_dirs[@]} | tr '/' ' '))

	for dof in ${sfm_a[@]:1}
	do
		sdof=$([ -f $dof ] && realpath $dof || $prt $dof)
		if [[ " ${sysdbl[@]} " != *"$sdof"* || $1 = '-r'  && "${sfm_a[@]:1}" != "${rootfs_dirs[@]}" && "${sfm_a[@]:1}" != "${rootfs_dirs2[@]}" && "${sfm_a[@]:1}" != "${rootfs_dirs3[@]}" || $1 = "-c" || $1 = "-rc" ]]
		then
			case ${sfm_a[0]} in
				'-d')
					if [[ ! -d "$dof" ]]
					then
						$ir mkdir "$dof"
						[[ $sfm_verbose = 1 ]] && output -t "Directory “$dof” maked"
					fi
				;;
				'-f')
					if [[ ! -e "$dof" ]]
					then
						$ir touch "$dof"
						[[ $sfm_verbose = 1 ]] && output -t "File “$dof” maked"
					fi
				;;
				'-r')
					if [[ -e "$dof" ]]
					then
						$ir rm -rf "$dof"
						dof_exists=1
					elif [[ -d "$dof" ]]
					then
						$ir rm -rf "$dof"
						dof_exists=1
					fi
					[[ $sfm_verbose = 1 && $dof_exists = 1 ]] && output -t "“$dof” removed"
					[[ $sfm_verbose = 1 && -z $dof_exists ]] && output  -a 'SFM' "“$dof” does not exist"
				;;
				'-rd')
					if [[ -d "$dof" ]]
					then
						$ir rmdir --ignore-fail-on-non-empty "$dof"
					fi
					[[ $sfm_verbose = 1 ]] && output -t "Dir “$dof” removed"
				;;
				'-c')
					if [[ -e "$dof" ]]
					then
						$ir cat "$dof"
					fi
				;;
				'-rc')
					if [[ -e "$dof" ]]
					then
						source "$dof"
					fi
				;;
			esac
		else
			output -a "SFM $1" "Cannot alter “$dof”"
		fi
	done
}
bmr(){
bmr_a=($@)
	[[ ! -f $bmr_db ]] && return 1 #return when the db file doesn't exists

	## Data
	log_hist=($(cat $bmr_db))
	line=($(grep -- "${bmr_a[1]} ${bmr_a[2]}" $bmr_db))
	output_index="$(output -qi)"
	blog_date_str="${date_f[0]}$(date +${date_f[1]})"

	## Switches the bmr verbosity for untrusted executions.
	btest -master && blog_verbose=0 || blog_verbose=1

	## change database file
	[[ ${bmr_a[1]} = 'db='* ]] && declare ${bmr_a[1]} && bmr_db=$db && unset bmr_a[1] db

	## Helper
	[[ $1 = "-h" ]] && $prt "$(output -T "$name_upper Register")

$(output -t "Syntax")
  bmr -rg @keyname value1 value2 ...

$(output -t "Commands")
  -rg : Register a line. Use “-rgt” instead to instert a timestamp.
  -srg : Register a single line that can only be updated. Use “-srgt” instead to instert a timestamp.
  -rm : Remove lines by @key.
  -gl : Get lines by @key. Use “-glf” instead to format the line for visibility.
  -gd : Get the line data by @key. Works fine only with single data lines.
  -ed : Substitutes a the data line and keep the @key.
  -sub : Substitutes one line to another.
  -ail : Insert items in a line.
  -ril : Remove items in a line.
  -o : Format the line using the output function. Works fine only with single data lines.

$(output -t "Data Types")
  -d : Data.
  -a : Alert.
  -s : Sucess.
  -e : Error.

$(output -t "Using other database")
  You can thange the database declaring the “db=yourdbfile” variable in the first argument.
  $(output -m 'Ex:') bmr db=~/my-db args..."

	## Handy shortcuts
	case $1 in
		-rg|-rgt|-srg|-srgt|-gl|-glf|-gd|-rm|-o) #automatically adds a “-d” data type to a line in some insertions for convenience.
			if [[  $output_index != *"$2"* ]]
			then
				bmr_a=($1 '-d' ${bmr_a[@]:1})
				line=($(grep -- "${bmr_a[1]} ${bmr_a[2]}" $bmr_db))
			fi
		;;
		@*) #adds a alert data type when the arguments are no insertion instructions and a @key are passed, useful for generate bundles alerts quickly.
			bmr_a=('-a' ${bmr_a[@]:0})
			line=($(grep -- "${bmr_a[1]} ${bmr_a[2]}" $bmr_db))
		;;
		-rg*|-srg*|-rm) #check root in inserctions that write in bmn database
			btest -root || return 1
		;;
	esac

	## Insertion Instructions
	case ${bmr_a[0]} in
	"-a"|"-e"|"-d") #quick alert and error register for bundles
	if [[ $output_index != *"${bmr_a[0]}"* || ${bmr_a[1]} != "${bkc}"* || ${bmr_a[@]:2} = *"${bkc}"* ]]
	then
		output -a syntax "bmr ${bmr_a[0]} “${bkc}key” “text arguments (cannot contain ${bkc})”"
		output -d dataTypes ${output_index[@]}
	else
		line=($(grep -- "${bmr_a[0]} ${bmr_a[1]}" $bmr_db))
		if [[ ! -z $line && ${bmr_a[0]} != "-d" && $line != "-e" ]]
		then
			sed -i "/${bmr_a[0]} ${bmr_a[1]}/d" $bmr_db
		fi
		if [[ $line != *"-e"* || ${bmr_a[0]} != "-a" ]]
		then
			echo "${bmr_a[*]}" >> $bmr_db
		fi
		if [[ $blog_verbose = 1 ]]
		then
			output $(echo "${bmr_a[*]}" | sed "s/${bkc}//g")
		fi
	fi
	;;
	'-o') #redirects the line output to the “output()” function.
		if [[ $output_index != *"${bmr_a[1]}"* || ${bmr_a[2]}  != "${bkc}"* || ${bmr_a[@]:3} = *"${bkc}"* ]]
		then
			output -a syntax "bmr ${bmr_a[0]} “-d” “${bkc}key” “text arguments (cannot contain ${bkc})”"
			output -d dataTypes ${output_index[@]}
		else
			output $(echo "${line[*]}" | sed "s/${bkc}//g")
		fi
	;;
	"-rg"|"-rgt") #register a custom value
		if [[ $output_index != *"${bmr_a[1]}"* || ${bmr_a[2]}  != "${bkc}"* || ${bmr_a[@]:3} = *"${bkc}"* ]]
		then
			output -a syntax "bmr ${bmr_a[0]} “-d” “${bkc}key” “text arguments (cannot contain ${bkc})”"
			output -d dataTypes ${output_index[@]}
		else
			if [ ${bmr_a[0]} = '-rgt' ]
			then
				bmr_a[2]="${bmr_a[2]}$blog_date_str"
			fi
			echo "${bmr_a[*]:1}" | sed "s/\n//g" >> $bmr_db
			[[ $blog_verbose = 1 ]] && output -s "bmr" "Line “$(echo "${bmr_a[*]:1}")” registered"
		fi
	;;
	"-srg"|"-srgt") # safe register, if the line exists, replace it with the newest one.
		if [[ $output_index != *"${bmr_a[1]}"* || ${bmr_a[2]}  != "${bkc}"* || ${bmr_a[@]:3} = *"${bkc}"* ]]
		then
			output -a syntax "bmr ${bmr_a[0]} “-d” “${bkc}key” “text arguments (cannot contain ${bkc})”"
			output -d dataTypes ${output_index[@]}
		else
			old_key=${bmr_a[2]}
			if [ ${bmr_a[0]} = '-srgt' ]
			then
				bmr_a[2]="${bmr_a[2]}$blog_date_str"
			fi
			if [ -z "$(bmr -gl ${bmr_a[1]} ${bmr_a[2]})" ]
			then
				echo "${bmr_a[*]:1}" | sed "s/\n//g" >> $bmr_db
			else
				sed -i "/${bmr_a[1]} $old_key/d" $bmr_db
				echo "${bmr_a[*]:1}" | sed "s/\n//g" >> $bmr_db
				unset old_key
			fi
			[[ $blog_verbose = 1 ]] && output -s "bmr" "Safe line “$(echo "${bmr_a[*]:1}")” registered"
		fi
	;;
	"-ail"|"-ril") #add and remove items in a line
		if [[ $output_index != *"${bmr_a[1]}"* || $3 != *"@"* || ${bmr_a[@]:3} = *"${bkc}"* ]]
		then
			output -a syntax "bmr ${bmr_a[0]} “-d” “${bkc}keyQwerry” “text arguments (cannot contain ${bkc})”"
			output -d dataTypes ${output_index[@]}
		else
			if [[ ! -z $line ]]
			then
				if [ ${bmr_a[0]} = "-ail" ]
				then
					sed -i "/${bmr_a[1]} ${bmr_a[2]}/d" $bmr_db
					echo "${line[*]} ${bmr_a[*]:3}" | sed "s/\n//g" >> $bmr_db
					[[ $blog_verbose = 1 ]] && output -s "bmr" "Added “${bmr_a[*]:3}” in line “${line[*]}”"
				else
					bmr_last_bv=$blog_verbose
					bmr_last_line="${line[*]}"
					bmr_irm="${bmr_a[*]:3}"
					blog_verbose=0
					for item in ${bmr_a[@]:3}
					do
						[[ -z $sbl ]] && sbl="${line[*]:2}"
						sbl="$(echo "$sbl" | sed "s/$item//")"
					done
					bmr -sub ${bmr_a[1]} ${bmr_a[2]} ${bmr_a[1]} ${bmr_a[2]} $sbl
					[[ $bmr_last_bv = 1 ]] && output -s "bmr" "Removed “$bmr_irm” in line “$bmr_last_line”"
				fi
			fi
		fi
	;;
	"-ed") #edit a line, keeps the previous key
		if [[ $output_index != *"${bmr_a[1]}"* || $3 != *"${bkc}"* || ${bmr_a[@]:3} = *"${bkc}"* ]]
		then
			output -a syntax "bmr ${bmr_a[0]} “-d” “${bkc}keyQwerry” “text arguments (cannot contain ${bkc})”"
			output -d dataTypes ${output_index[@]}
		else
			if [[ ! -z $line ]]
			then
				sed -i "/${bmr_a[1]} ${bmr_a[2]}/d" $bmr_db
				echo "${bmr_a[1]} ${bmr_a[2]} ${bmr_a[*]:3}" | sed "s/\n//g" >> $bmr_db
				[[ $blog_verbose = 1 ]] && output -s "bmr" "Line “${line[1]}” edited : [${line[@]:2}] >> [${bmr_a[*]:3}]"
			fi
		fi
	;;
	"-sub") #substitute the line
		if [[ $output_index != *"${bmr_a[1]}"* || ${bmr_a[2]}  != "${bkc}"* ]] ||  [[ $output_index != *"$4"* || $5 != "${bkc}"* || ${bmr_a[@]:5} = *"${bkc}"* ]]
		then
			output -a syntax "bmr ${bmr_a[0]} “-d” “${bkc}keyQwerry” “-d” “${bkc}key” “text arguments (cannot contain ${bkc})”"
			output -d dataTypes ${output_index[@]}
		else
			if [[ ! -z $line ]]
			then
				sed -i "/${bmr_a[1]} ${bmr_a[2]}/d" $bmr_db
				echo "${bmr_a[*]:3}" | sed "s/\n//g" >> $bmr_db
				[[ $blog_verbose = 1 ]] && output -s "bmr" "Line “${line[@]}” substituted to “$(echo "${bmr_a[*]:3}")”"
			fi
		fi
	;;
	"-rm") #remove a type and key line
		if  [[ $output_index != *"${bmr_a[1]}"* || ${bmr_a[2]}  != "${bkc}"* ]]
		then
			output -a syntax "bmr ${bmr_a[0]} “-d” “${bkc}key”"
			output -d dataTypes ${output_index[@]}
		else
			sed -i "/${bmr_a[1]} ${bmr_a[2]}/d" $bmr_db
			[[ $blog_verbose = 1 ]] && output -a "bmr" "Line “${line[@]}” removed"
		fi
	;;
	"-rma") #delete all key lines
		if  [[ "${bmr_a[1]}" != "${bkc}"* ]]
		then
			output -a syntax 'bmr -del “${bkc}key”'
		else
			sed -i "/${bmr_a[1]}/d" $bmr_db
			[[ $blog_verbose = 1 ]] && output -a "bmr" "All lines with the key “${bmr_a[1]}” removed"
		fi
	;;
	"-gl"|"-glf") #returns the line with the found value, -glf for remove @.
		if  [[ $output_index != *"${bmr_a[1]}"* || ${bmr_a[2]}  != "${bkc}"* ]]
		then
			output -a syntax "bmr ${bmr_a[0]} “-d” “${bkc}key”"
			output -d dataTypes ${output_index[@]}
		else
			if [[ ${bmr_a[0]} = "-gl" ]]
			then
				[ ! -z $line ] && grep -- "${bmr_a[1]} ${bmr_a[2]}" $bmr_db
			else
				[ ! -z $line ] && grep -- "${bmr_a[1]} ${bmr_a[2]}" $bmr_db | sed "s/${bkc}//" | sed "s/${date_f[0]}/ /" | sed "s/${bmr_a[1]}//"
			fi
		fi
	;;
	"-gal") #returns all the key lines
		if  [[ "${bmr_a[1]}" != "${bkc}"* ]]
		then
			output -d "syntax" "bmr ${bmr_a[0]} “${bkc}key”"
		else
			grep -- "${bmr_a[1]}" $bmr_db
		fi
	;;
	"-gd") #returns only the data without type or key
		if  [[ $output_index != *"${bmr_a[1]}"* || ${bmr_a[2]}  != "${bkc}"* ]]
		then
			output -a syntax "bmr ${bmr_a[0]} “-d” “${bkc}key”"
			output -d dataTypes ${output_index[@]}
		else
			[ ! -z $line ] && echo "${line[*]:2}"
		fi
	;;
	esac
}

## Package Install
pkg_parser(){
	[[ $patch_mode = 1 ]] && return 0
	case $1 in
		'parse')
			[[ ! -e $2 ]] && return 1
			unset to_install to_remove pkg_flag
			for i in $(cat $2)
			do
				case $i in
				install:|remove:)
					pkg_flag=$i
				;;
				'#main'|'#flatpak')
					pkgm_flag=$i
					pkgm_reg+=($i)
				;;
				*)
					#main
					[[ $pkg_flag = "install:" && $pkgm_flag = '#main' ]] && to_install_main+=($i)
					[[ $pkg_flag = "remove:" && $pkgm_flag = '#main' ]] && to_remove_main+=($i)
					#flatpak
					[[ $pkg_flag = "install:" && $pkgm_flag = '#flatpak' ]] && to_install_fp+=($i)
					[[ $pkg_flag = "remove:" && $pkgm_flag = '#flatpak' ]] && to_remove_fp+=($i)
				;;
				esac
			done
		;;
		'list_pkgs')
			case $2 in
				main)
					[[ -n "${to_install_main[*]}" ]] && output -d "to install" "${to_install_main[*]}"
					[[ -n "${to_remove_main[*]}" ]] && output -d "to remove" "${to_remove_main[*]}"
				;;
				fp)
					[[ -n "${to_install_fp[*]}" ]] && output -d "to install" "${to_install_fp[*]}"
					[[ -n "${to_remove_fp[*]}" ]] && output -d "to remove" "${to_remove_fp[*]}"
				;;
			esac
		;;
		'clean')
			pkg_flag="null"
			[[ $2 = 'main' ]] && unset to_install_main to_remove_main
			[[ $2 = 'fp' ]] && unset to_install_fp to_remove_fp
		;;
		'check')
			case $2 in
				'fp')
					pkgs_in=$(flatpak list)
				;;
				'pma')
					output -t 'Checking installed packages'
					pkgs_in=($(pma -l "${to_install_main[*]}"))
				;;
				'pma-in')
					pkg_parser check pma
					output -t 'Checking packages in repository'
					pkgs_in_repo=($(pma -s "${to_install_main[*]}"))
				;;
			esac
		;;
	esac
}
pkg_install(){
	[[ $patch_mode = 1 ]] && return 0
	## Distro Pkgs
	[[ -z $1 ]] && pkg_parser parse packages || pkg_parser parse $1
	if [[ ${pkgm_reg[*]} = *"#main"* ]]
	then

		output -p $pm "Validating packages"
		pkg_parser check pma-in &> $dnull
		pkg_parser list_pkgs main ; $pnl

		if [[ $pm_update = 1 ]]
		then
			output -p $pm "Updating Packages"
			if [[ $verbose_mode = 1 ]]
			then
				pma -u
			else
				pma -u &> $dnull
			fi
		fi

		for i in ${to_install_main[*]}
		do
			output -t "Installing $i"
			if [[ $verbose_mode = 1 ]]
			then
				pma -iy "$i"
			else
				pma -iy "$i" &> $dnull
			fi
		done
		$pnl

		if [[ ! -z $to_remove_main ]]
		then
			pkg_parser check pma &> $dnull

			for i in ${to_remove_main[*]}
			do
				if [[ " ${pkgs_in[@]} " = *" $i"* ]]
				then
					output -t "Removing $i"
					if [[ $verbose_mode = 1 ]]
					then
						pma -ry "$i"
					else
						pma -ry "$i" &> $dnull
					fi
				else
					output -t "Removing $i"
					output -s "$pm" "“$i” is not installed"
				fi
			done
			pkg_parser clean main
		fi
	fi

	## Flatpaks
	if [[ ${pkgm_reg[*]} = *"#flatpak"* ]]
	then
		output -hT "Flatpak packages setup | “$bnd_name”"
		output -p "Flatpak" "Validating packages"
		pkg_parser list_pkgs fp ; $pnl

		if [[ $pm_update = 1 ]]
		then
			output -t 'Uptating Flathub'
			$ir flatpak update -y
		fi
		pkg_parser check fp
		for i in ${to_install_fp[*]}
		do
			if [[ "$pkgs_in" = *"$i"* ]]
			then
				output -t "Installing $i"
				output -s "flatpak" "“$i” is already installed"
			else
				output -t "Installing $i"
				if [[ $verbose_mode = 1 ]]
				then
					$ir flatpak $fp_mode install  $i -y
				else
					$ir flatpak $fp_mode install $i -y &> $dnull
				fi
			fi
		done
		$pnl

		if [[ ! -z $to_remove_fp ]]
		then
			pkg_parser check fp
			for i in ${to_remove_fp[*]}
			do
				if [[ "$pkgs_in" = *"$i"* ]]
				then
					output -t "Removing $i"
					if [[ $verbose_mode = 1 ]]
					then
						$ir flatpak uninstall $fp_mode $i -y
					else
						$ir flatpak uninstall $fp_mode $i -y 2> $dnull
					fi
				else
					output -t "Removing $i"
					output -s "flatpak" "“$i” is not installed"
				fi
			done
			pkg_parser clean fp
		fi
	fi

	unset pkgm_reg
}

## Bundle Process
bnd_parser(){
bndp_a=($($prt $1|sed "s/:/ /"))
	case $1 in
	'-pbf') #print bnd flags
		if [[ ! -z $bnd_flags ]]
		then
			$prt ":${bnd_pre_flags[@]}"
		fi
	;;
	*) #set flags
		unset bnd_f bnd_pre_flags bnd_flags bnd_raw_name bnd_pre_name bnd_name
		bndf=${bndp_a[0]}
		bnd_raw_name=$1
		bnd_pre_name=($($prt $bndf|tr '/' ' '))
		bnd_name=$($prt ${bnd_pre_name[-1]} | sed "s/.$file_format//")
		bnd_pre_flags=($($prt ${bndp_a[1]} | sed s/'\],'/'\] '/g | sed s/',\['/' \['/g))

		for flag in ${bnd_pre_flags[@]}
		do
			if [[ $flag = '['*']' ]]
			then
				bnd_flags+=($($prt $flag | tr '[]' ' '))
			else
				bnd_flags+=($($prt $flag | tr ',' ' '))
			fi
		done
	;;
	esac
}
download(){
	btest -env -master || return 1
	sfm -r $1.$file_format
	if [[ $lc_repo = 0 ]] || [ $2 = 1 ]
	then
		output -p $name "Downloading “$1”"
		btest -net || return 1
		if [[ $verbose_mode = 1 ]]
		then
			$dl $repo/$1.$file_format
		else
			$dl -q $repo/$1.$file_format
		fi
		btest -file="$bnd_dir/$1.$file_format" || return 1
	else
		output -p $name "Importing “$1”"
		output -d "dir" $lc_repo
		$cp $lc_repo/$1.$file_format $bnd_dir/
		btest -file="$bnd_dir/$1.$file_format" || return 1
	fi
	# output -l "files" "$(ls . | grep $1.$file_format)"
	ls .
}
unpack(){
	btest -env -master || return 1
	output -p $name "Unpacking “$1”"
	sfm -r $1/
	sfm -d $1/
	tar -xf $1.$file_format -C $1/
	sfm -r $1.$file_format
	ls $bnd_dir/$1/
}
cook(){
	btest -env -master || return 1
	bndid=$1
	cd $bndid/
	users=('/root' '/etc/skel' $(for udr in $(ls /home) ; do $prt "/home/$udr" ; done))
	[[ -e @homefs ]] && homefs_dirs=($(ls -a @homefs/ ))
	[[ -e @usersfs ]] && usersfs_dirs=($(ls -a @usersfs/ ))
	[[ -e @rootfs ]] && bnd_rootfs_dirs=($(ls -a @rootfs/ ))

	## Packages installation
	[[ -f packages || -f flatpaks ]] && output -hT "System packages setup | “$bnd_name”" && pkg_install


	[[ -e @rootfs || -e @homefs || -e @usersfs ]] &&  output -hT "File system setup | “$bnd_name”"
	## Root file system auto writing
	if [[ -e @rootfs ]]
	then
		output -p $name "Writing “$bndid” root file system"
		ls -a \@rootfs
		if [[ $verbose_mode = 1 ]]
		then
			$cp \@rootfs/* /
			$cp \@rootfs/.* /
		else
			$cp \@rootfs/* / &> $dnull
			$cp \@rootfs/.* / &> $dnull
		fi
	fi
	## Current user home file system auto writing
	if [[ -e @homefs ]]
	then
		output -p $name "Writing “$bndid” home file system"
		ls -a \@homefs
		if [[ $verbose_mode = 1 ]]
		then
			$set_owner @homefs/* @homefs/.*
			cp -pR \@homefs/* $h/
			cp -pR \@homefs/.* $h/
		else
			$set_owner @homefs/* @homefs/.* &> $dnull
			cp -pR \@homefs/* $h/ &> $dnull
			cp -pR \@homefs/.* $h/ &> $dnull
		fi
	fi
	## All user homes file system auto writing
	if [[ -e @usersfs ]]
	then
		output -p $name "Writing “$bndid” users file system"
		ls -a \@usersfs
		for user in ${users[@]}
		do
			if [[ $user = "/home/"* ]] ##&& $cho md:md -R $(echo $h/.* $h/* | sed s/$(echo $lc_dir | sed s/'\/'/'\\\/'/g)//)
			then
				for i in ${usersfs_dirs[@]:2}
				do
					userarr=($($prt $user | tr '/' ' ' ))
					if [[ $verbose_mode = 1 ]]
					then
						$cp "@usersfs/"$i /home/${userarr[1]}/
						$cho ${userarr[1]}:${userarr[1]} -R /home/${userarr[1]}/$i
					else
						$cp "@usersfs/"$i /home/${userarr[1]}/ &> $dnull
						$cho ${userarr[1]}:${userarr[1]} -R /home/${userarr[1]}/$i &> $dnull
					fi
				done
			else
				for i in ${usersfs_dirs[@]:2}
				do
					if [[ $verbose_mode = 1 ]]
					then
						$cp "@usersfs/"$i $user/
					else
					 $cp "@usersfs/"$i $user/ &> $dnull
					fi
				done
			fi
			output -t "“$user” writed"
		done
	fi

	## Recipe file process
	if [[ -e recipe ]]
	then
		output -bhT "Executing “$bndid$(bnd_parser -pbf)” Recipe"
		$elf recipe
		[[ $bnd_rm_mode = 1 ]] && bmr -srg @${bndid}_mode 1
		$rex "$bndid" ${bnd_flags[@]}
	fi

	## Verify alerts in BMR Database
	recipe_log=($(bmr -gal "@$bndid "))
	bmr -rm -a "@$bndid "
	bmr -rm -e "@$bndid "
	bmr -rm -d "@${bndid}_mode "
	$pnl
	[[ " ${recipe_log[@]} " = *" -a "* ]] && output -at "“$bndid$(bnd_parser -pbf)” Returned Alerts"
	[[ " ${recipe_log[@]} " = *" -e "* ]] && output -et "“$bndid$(bnd_parser -pbf)” Returned Errors"
	output -bhT "“$bndid$(bnd_parser -pbf)” Finished"
}
bnd_pack(){
	current_dir=./
	if [[ -d $1 ]]
	then
		cd $1
		tar -zcvf "$current_dir/$1.$file_format" *
		cd $current_dir
	else
		output -e $name "Directory “$1” does not exist"
	fi
}

## Script Management
setup(){
	args=($*)
	btest -root -installer || return 1
	cdir=$(pwd)
	unset pm u h repo lc_repo
	source config
	output 0
#Detect custom bin path
	[[ $2 = "cmd_srcd="* ]] && declare $2 && unset ${args[1]}
#Creating directories
	output -hT "$name_upper installation"
	sfm -d $pdir $bnd_dir $cfg $hlc $hsr
	sfm -f $init_file $bmr_db
	$cp $script "$pdir/source"
	$prt "#!/bin/sh\nexec bash $pdir/source" '$*' > $cmd_srcd/$name
	$elf $cmd_srcd/$name "$pdir/source"
#Init file buid
	$prt "source $pdir/source" > $init_file
	$prt 'export PS1="\\n“\w”\\n$(output -d $name)"\nalias b="$editor $pdir/source"\nalias q="exit 0"\nalias c="clear"\nalias s="$editor $pdir/source"\nalias i="$editor $init_file"\nalias r="$editor $pdir/release"\nalias d="$editor $bmr_db"\nalias h="$prt +\\n b: Edit $name_upper source\\n i: Edit init\\n r: Edit release\\n d: Edit bmr global database\\n c: Clear prompt\\n h: Help\\n q: Exit+"' | tr '+' "'" >> $init_file
#Package manager autodetect
	if [[ -z $pm ]]
	then
		output -p $name "Detecting Package Manager"
		pma -qpm 2> .log
		pm=$pm_detected
	else
		output -p $name "Custom Package Manager from “config”"
	fi
	output -t "Package Manager : $pm"
#Detecting home and user
	output -p $name "Detecting Home Directory and User"
	detect_user_props
	output -t "Default Home : $h"
	output -t "Default User : $u"
	output -a ATTENTION "If you run this program outside your home directory the directory defined in this setup will be used."
#Installing dependencies
	output -p $name "Installing Dependencies"
	pma -uy
	for i in ${deps[@]}
	do
		output -t "$pm/install: $i"
		pma -iy $i
	done
#Saving bmn configurations
	if [[ -z "${args[1]}" ]]
	then
		if [ -e config ]
		then
			bconfig -setup
#Downloading repository release
			query_bnd -rU
			output -hT "$name_upper instelled with portable repo file"
			output -d 'repository' "$repo"
		else
			output -e "install error" "required portable 'repo' file, or type the repository url address last. "
			exit 1
		fi
	else
# 		$src $cfg_file
#Downloading repository release
		repo=${args[1]}
		bconfig -setup
		query_bnd -rU
		output -hT "$name_upper instaled"
	fi
	bmr -rgt @setup "$name target “$cmd_srcd”. pm=$pm, h=$h, u=$u, repo=$repo"

cd "$cdir"
#Installing Package Manager Abstractor
	bmn -diV tools/pma
#Installing BMN Register
	bmn -diV tools/bmr
}
bconfig(){
	bcfg_a=($*)
	case $1 in
	-read)
		btest -env -cfg=$2 || return 1
		bmr -gd @bmn_$2
	;;
	-list)
		btest -env || return 1
		output -T "BMN Settings"
		bmr -glf @bmn_$2 | sed s/'bmn_'/''/g
	;;
	-set)
		btest -cfg=$2 -env -root || return 1
		bmr -srg @bmn_$2 ${bcfg_a[*]:2}
	;;
	-setup)
		btest -env -root || return 1
		bmr -srg @bmn_pm $pm
		bmr -srg @bmn_user_home $h
		bmr -srg @bmn_user_name $u
		bmr -srg @bmn_repo $repo
		bmr -srg @bmn_lc_repo $lc_repo
	;;
	esac
}
bmn_update(){
	btest -env -root -master || return 1
	output -hT "Updating $name_upper Script"
	bin_srcd=($(cat $init_file))
	cmd_bin=${bin_srcd[1]}
	if [[ -z $1 ]]
	then
		current_dir=./
		output -p $name 'Downloading Script'
		btest -net || return 1
		output -d 'Source' $script_src
		cd $pdir
		$dl $script_src
		cd $current_dir
	else
		script_src="$1"
		output -p $name 'Installing from local'
		output -d 'local' $script_src
		$cp $script_src $pdir/
	fi
	bmr -srgt @update "from “$script_src”."
	output -p $name 'Installing Script'
	$mv "$pdir/$name.sh" $cmd_bin
	$elf $cmd_bin
	output -hT "$name_upper Script Updated"
}
query_bnd(){
if [[ $1 = '-rU' ]] #Condition for update release file
	then
		btest -env -root || return 1
		current_dir=./
		output -hT "Updating Repository"
		cd $pdir
		sfm -r $pdir/release
		if [[ $lc_repo = 0 ]]
		then
			output -p $name "Downloading Release"
			btest -net || return 1
			$dl $repo/release
		else
			output -p $name "Importing Release"
			output -d "dir" $lc_repo
			$cp $lc_repo/release .
		fi
		bmr -rm @release
		bmr -rgt @release $($cat $pdir/release)
		output -hT s "Repository Updated"
		cd $current_dir
fi
if [[ $1 = '-srU' ]] #Condition for update release file
	then
		btest -env -root || return 1
		current_dir=./
		output -hT "Updating Repository"
		cd $pdir
		sfm -r $pdir/release
		if [[ $lc_repo = 0 ]]
		then
			output -p $name "Downloading Release"
			btest -net || return 1
			$dl -q $repo/release
		else
			output -p $name "Importing Release"
			output -d "dir" $lc_repo
			$cp $lc_repo/release .
		fi
		bmr -rm @release
		bmr -rgt @release $($cat $pdir/release)
		output -p $name "Repository Updated"
		cd $current_dir
	else #Until search bundles in current release file
		## Import and verify release file
		if [[ ! -e $pdir/release ]]
		then
			output -e "Error / No release file' 'Use “$name -rU” to download."
			return 1
		fi
		## Bundles list and search output
		rel_h=()
		case $1 in
		"") #List all
			output -hT "Avaliable bundles"
			for bnd in ${release[@]}
			do
				output -t "$bnd"
			done
		;;
		*) #List using regex
			output -hT "Results for “$1”"
			for argb in $*
			do
				for bnd in ${release[@]}
				do
					if [[ $bnd = *"$argb"* && ${rel_h[@]} != *"$bnd"* ]]
					then
						output -t "$bnd"
						rel_h+=($bnd)
					fi
				done
			done
		;;
		esac
	fi
}
enable_extras(){
	btest -net -root || return 1
	for i in $*
	do
		if [[ $i = flatpak ]]
		then
			output -hT "Configuring flatpak"
			output -p $name "Installing flatpak"
			pma -i flatpak
			output -p $name "Adding Flathub"
			$flatpak_remote $flathub
			output -hT "flatpak enabled"
			bmr -rgt @extras "“flatpak” enabled -> remote=“$flathub”, mode=“$fp_mode”."
		fi
		if [[ $i = snap ]]
		then
			$prt "soom..."
		fi
	done
exit
}
detect_user_props(){
	pwdp=($(pwd|tr '/' ' '))
	if [[ "${pwdp[0]}" = "home" ]]
	then
		h="/home/${pwdp[1]}"
		u="${pwdp[1]}"
	elif [[ "${pwdp[0]}" = "root" ]]
	then
		h="/root"
		u="root"
	fi
}
btest(){
	## Static error texts
	declare -A bterr
	bterr['-root']="-ahT “$name $cmd” needs root privileges"
	bterr['-net']="-ehT No internet connection"
	bterr['-env']="-ahT BMN environment not correctly configured"
	bterr['-data']="-ahT BMR: Some configuration data are missing"
	bterr['-api']="-ahT Invalid “${args[1]}” api call"
	bterr['-cfg']="-ahT Invalid configuration key. Run “$name -lc” to view the avaliable keys"
	ef=0

	## Tests
	for err_type in $*
	do
		err_a=($($prt $err_type | tr '=' ' '))
		err_test="${err_a[0]}"
		err_flags="${err_a[1]}"
		if [[ " ${tested[*]} " != *"$err_type"* ]]
		then
			tested+=($err_type)
			case $err_test in
				-root)
					[[ $UID != 0 ]] && ef=1
				;;
				-net)
					wget -q --spider www.google.com
					[[ $? != 0 ]] && ef=1
				;;
				-master)
					ef=1 && [[ $0 = "/etc/bmn/source" || $0 = "bmn.sh" ]] && ef=0
				;;
				-installer)
					ef=1 && [[ $0 = "bmn.sh" ]] && ef=0
				;;
				-env)
					#[[ ! -d $pdir && ! -d $bnd_dir && ! -f $init_file && ! -f $bmr_db ]] && ef=1
					#[[ -z $pm && -z $repo && -z $lc_repo && -z $h && -z $u ]] && ef=1
				;;
				-data)
					[[ -z $pm || -z $h || -z $u || -z $repo || -z $lc_repo ]] && ef=1
				;;
				-api)
					[[ $err_flags != 'pma' && $err_flags != 'output' && $err_flags != 'bmr' ]] && ef=1
				;;
				-file)
					[[ ! -f $err_flags ]] && ef=1
				;;
				-cfg)
					[[ $err_flags != 'pm' && $err_flags != 'user_name' && $err_flags != 'user_home' && $err_flags != 'repo'&& $err_flags != 'lc_repo' ]] && ef=1
				;;
			esac
			## Dynamic error texts
			bterr['-file']="-ehT File “$err_flags” cannot be found"
			## Return and error output
			[[ ! -z "${bterr[$err_test]}" && $ef = 1 ]] && output ${bterr[$err_test]}
			[[ $ef = 1 ]] && unset tested && return $ef
		fi
	done
	return $ef
}
live_shell(){
	btest -env -root -master || return 1
	bash --init-file $init_file
	bmr -srgt @bsh_login
}
null(){
	return $?
}

### Program Start ###
bmn_data $*
for csi in ${!cs[*]} ; do alias -- "-$csi=${cs[$csi]}" ; done && shopt -s expand_aliases ### Cook Script build
btest -master && bmn_init $*
