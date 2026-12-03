
activityAndNoteDialog2={}

-- 关闭板子时，找到所有new过的dialog，调用dispose
function activityAndNoteDialog2:dispose()
	if G_checkSwitchOpen("acLoadPlist") then
		if self.dialogTb then
			local noDelTb = {'nsx','rcxl1','rcxl2',"hhjs","wlzcm","lshg",'rjdj','mrdlzx','tthq','dlft',"foolday2022","ftlb",'fqzz','qmqg',"nzcx","qcbs",'xytz',"jzpy",'rjdj2',"hstqd","yhzc","jynd","zbjlds","hllx","zjbp","ftyx","ljmx","jjry","lpbx","jyzdy","ydcz","lhljBox","yxrhl","qbqq"}
			for k,v in pairs(self.dialogTb) do
				local isNoDel = false
				for k2,v2 in pairs(noDelTb) do
					if v2 == k then
						isNoDel = true
						print("这个活动不调用dispose", k)
					end
				end
				if isNoDel==false and v and v.openDialog and v.openDialog.dispose and v.isNew then
					print("删除活动........................", k)
					v.openDialog:dispose()
				end
			end
		end
		self.dialogTb = nil
	end
end

function activityAndNoteDialog2:getAcData(key)
	if G_checkSwitchOpen("acLoadPlist") then
		-- 确保多次获取只会创建一次，这里存的是点开活动按钮后new的活动，单独打开的活动面板再外面单独创建的，不再这里
		if self.dialogTb == nil then
			self.dialogTb = {}
		end
		if self.dialogTb[key] then
			return self.dialogTb[key]
		else
			print("创建活动........................", key)
		end
	end
	local acTitle = "activity_"..key.."_title"
	local acIconUrl = "new_Icon_novicePacks.png"--图标背景
	local openDialog
	local tabTb
	local addIconStr--图标名字
	local addIconScale=1--图标缩放比例
	local addIcon--图标
	local otherAcKey = {xplr=1,yzrq=1,cskf=2,jldh=2,jyxz=2,xssh=3,dxwj=1,yxzhq=2,xyc=1,zjql=2,stxd=2,tzjh=2,rqxt=1,jjzb=3,gdxy=2,slht=2}
	local isNew = nil

	if key=="wdyo" then
		acTitle="activity_loversDay_title"
		openDialog=acLoversDayDialog
		tabTb={getlocal("activity_loversDay_tab1"),getlocal("activity_loversDay_tab2")}
		acIconUrl="new_Icon_novicePacks.png"
	elseif key == "totalRecharge" then
		openDialog = acTotalRechargeDialog
		acIconUrl = "new_Icon_BG.png"
		addIconStr = "new_GoldImage.png"
	elseif key == "bindTotalRecharge" then
		openDialog = acBind_TotalRechargeDialog
		addIconStr = "new_acBind_totalrecharge_icon.png"
	elseif key == "totalRecharge2" then
		openDialog = acTotalRecharge2Dialog
		acIconUrl = "new_Icon_BG.png"
		addIconStr = "new_GoldImage.png"
	elseif key =="dayRecharge" then
		acIconUrl = "new_Icon_BG.png"
		openDialog = acDayRechargeDialog
		local version = acDayRechargeVoApi:getVersion()
		if version and version ==3 then
			addIconStr="new_GoldImage.png"
			acTitle = "activity_dayRecharge_title_3"
			addIconScale=0.4
		else
			addIconStr="new_GoldImage.png"
			acTitle = "activity_dayRecharge_title"
		end
	elseif key == "bindDayRecharge" then
		openDialog = acBind_DayRechargeDialog
		addIconStr="new_acBind_dayRecharge_icon.png"
	elseif key=="bindcontinueRecharge" then
		acTitle = "activity_continueRecharge_title"
		openDialog=acBind_ContinueRechargeDialog
		acIconUrl = "new_ac_continueRecharge_icon.png"
	elseif key=="bindrestricted" then
		openDialog=acBind_RestrictedDialog
		acIconUrl = "new_ac_bindrestricted_icon.png"
	elseif key=="armorCollect" then
		openDialog=acArmorCollectDialog
		acIconUrl = "new_acArmorCollect_icon.png"
	elseif key=="armorUp" then
		openDialog=acArmorUpDialog
		acIconUrl = "new_acArmorUp_icon.png"
	elseif key=="armorRestricted" then
		openDialog=acArmorRestrictedDialog
		acIconUrl = "new_acArmorRestricted_icon.png"
	elseif key=="armorStreng" then
		openDialog=acArmorStrengDialog
		acIconUrl = "new_acArmorStreng_icon.png"
	elseif key=="luckcard" then
		acLuckyPokerVoApi:setActiveName(key)
		acTitle = "activity_luckyPoker_title"
		acIconUrl = acLuckyPokerVoApi:getBigRewardTb(key).pic
		tabTb ={getlocal("activity_wheelFortune_subTitle_1"),getlocal("activity_TitaniumOfharvest_tab3")}
		openDialog=acLuckyPokerFrameDialog:new()
		isNew = true
	elseif key=="hothero" then
		acTitle = "activity_hotHero_title"
		local heroId = acHotHeroVoApi:getHeroIdList()[1]
		acIconUrl = "new_Icon_BG.png"
		addIcon=heroVoApi:getHeroIcon(heroId)
		addIconScale = 0.5
		openDialog=acHotHeroDialog:new()
		isNew = true
	elseif key=="silentHunter" then
		tabTb ={getlocal("activity_silentHunter_tab1"),getlocal("activity_silentHunter_tab2")}
		openDialog=acSilentHunterDialog
		acIconUrl = "new_acSilentHunterIcon.png"
	elseif key=="userreturn" then
		openDialog=acOldPlayerBackDialog
		acIconUrl = "new_ac_oldPlayerBack_icon.png"
	elseif key=="zongzizuozhan" then
		tabTb ={getlocal("activity_dragonBF_subtitle1"),getlocal("activity_dragonBF_subtitle2")}
		openDialog=acDragonBFDialog
		acIconUrl = "new_acdragonBF_icon.png"
	elseif key=="xuanshangtask" then
		tabTb ={getlocal("ac_rewardTask_tab1"),getlocal("ac_rewardTask_tab2")}
		openDialog=acRewardTaskDialog
		acIconUrl = "new_acRewardTaskIcon.png"
	elseif key == "chaowuplan" then
		tabTb ={getlocal("ac_wawaji_tab1"),getlocal("ac_wawaji_tab2")}
		openDialog = acWaWaJiDialog
		acIconUrl = "new_wawa_icon.png"
	elseif key=="catchmouse" then
		tabTb ={getlocal("ac_catchmouse_tab1"),getlocal("ac_catchmouse_tab2")}
		openDialog=acCatchMouseDialog
		acIconUrl = "new_acCM_icon.png"
	elseif key=="lighttower" then
		-- local vo=acLighttowerVoApi:getAcVo()
	   	-- if vo.version and (vo.version==1 or vo.version==3 or vo.version==5) then
	   	-- 	tabTb ={getlocal("ac_lighttower_tab1"),getlocal("ac_lighttower_tab2")}
	   	-- else
	   	-- 	acTitle="activity_lighttower_title_v2"
	   	-- 	tabTb ={getlocal("ac_lighttower_tab1_v2"),getlocal("ac_lighttower_tab2_v2")}
	   	-- end
		tabTb ={getlocal("ac_lighttower_tab1"),getlocal("ac_lighttower_tab2")}
		openDialog=acLighttowerDialog
		acIconUrl = "acLighttower_enterIcon.png"
	elseif key=="collect" then
		tabTb ={getlocal("ac_collect_tab1"),getlocal("ac_collect_tab2")}
		openDialog=acCollectDialog
		acIconUrl = "new_acCollect_icon.png"
	elseif key=="pjyz" then
		tabTb ={getlocal("ac_pjyz_tab1"),getlocal("ac_pjyz_tab2")}
		openDialog=acPjyzDialog
		acIconUrl = "new_acpjyz_icon.png"
	elseif key=="heroelection" then
		tabTb ={getlocal("ac_heroelection_tab1"),getlocal("ac_heroelection_tab2")}
		openDialog=acHeroelectionDialog
		acIconUrl = "new_heroelection_icon.png"
	elseif key=="alientask" then
		openDialog=acAlientaskDialog
		acIconUrl = "new_acAlientask_icon.png"
	elseif key=="aliencampsite" then
		local vo=acAliencampsiteVoApi:getAcVo()
		if vo.cfg>2 then
			acTitle = "activity_aliencampsite_title2"
			tabTb ={getlocal("ac_aliencampsite_tab1_v2"),getlocal("ac_aliencampsite_tab2_v2")}
			openDialog=acAliencampsiteDialog
			acIconUrl = "new_Icon_BG.png"
			addIconStr = "new_aliencampsite_xxx_v2.png"
			addIconScale=0.6
		else
			tabTb ={getlocal("ac_aliencampsite_tab1"),getlocal("ac_aliencampsite_tab2")}
			openDialog=acAliencampsiteDialog
			acIconUrl = "new_aliencampsite_icon.png"
		end
	elseif key=="epichero" then
		if base.herorebirth==1 then
			openDialog=acEpicheroDialog_total
			tabTb ={getlocal("ac_epichero_tab1"),getlocal("ac_heroelection_tab2")}
		else
			openDialog=acEpicheroDialog
		end
		acIconUrl = "new_Icon_novicePacks.png"
		local mustgetHero=acEpicheroVoApi:mustGetHero()
        local hid,heroProductOrder=acEpicheroVoApi:getHidandheroProductOrder(mustgetHero)
        if hid and heroProductOrder then
			addIcon=heroVoApi:getHeroIcon(hid)
			addIconScale=0.65
        end
    elseif key=="huoxianmingjiang" then
    	acTitle = "activity_huoxianmingjiang_title1"
    	if base.herorebirth==1 then
    		openDialog=acHuoxianmingjiangDialog_total
			tabTb ={getlocal("ac_huoxianmingjiang_tab1"),getlocal("ac_heroelection_tab2")}
		else
			openDialog=acHuoxianmingjiangDialog
		end
		acIconUrl = "new_Icon_novicePacks.png"
		local acVo=acHuoxianmingjiangVoApi:getAcVo()
		if acVo.version==nil or acVo.version== 1 or acVo.version== 3 then
			addIcon=heroVoApi:getHeroIcon("h26")
		elseif acVo.version == 2 or acVo.version== 4 then
			addIcon=heroVoApi:getHeroIcon("h15")  
		end
		addIconScale=0.65
	elseif key=="docksupervisor" then
		tabTb ={getlocal("ac_docksupervisor_tab1"),getlocal("ac_docksupervisor_tab2")}
		openDialog=acDocksupervisorDialog
		acIconUrl = "new_acdsvr_icon.png"
	elseif key=="orgiasticday" then
		openDialog=acOrgiasticdayDialog
		acIconUrl = "new_acOrgiasticadayIcon.png"
	elseif key=="beerfestival" then
		tabTb ={getlocal("ac_beerfestival_tab1"),getlocal("ac_beerfestival_tab2")}
		openDialog=acBeerfestivalDialog
		local appear=acBeerfestivalVoApi:getAppear()
		if appear > 1 then
			addIconStr = "new_acBeerDay_enterIcon_v"..appear..".png"
			acIconUrl = "new_Icon_BG.png"
			addIconScale=0.8
		else
			acIconUrl = "new_acBeerDay_icon.png"
		end
	elseif key=="allianceshare" then
		openDialog=acAllianceshareDialog
		tabTb ={getlocal("ac_allianceshare_tab1"),getlocal("ac_allianceshare_tab2")}
		acIconUrl = "new_allianceshare_icon.png"
	elseif key=="gqlh" then
		tabTb ={getlocal("ac_Gqlh_tab1"),getlocal("ac_Gqlh_tab2")}
		openDialog=acGqlhDialog
		local appear = acGqlhVoApi:getAppear()
		if appear > 1 then
			acIconUrl = "new_Icon_BG.png"
			addIconStr = "new_acGqlh_icon_v"..appear..".png"
			addIconScale=0.76
		else
			acIconUrl = "new_acGqlh_icon.png"
		end
	elseif key=="wqyf" then
		tabTb ={getlocal("ac_wqyf_tab1"),getlocal("ac_wqyf_tab2")}
		openDialog=acWqyfDialog
		acIconUrl = "acWqyf_icon_v16.png"
	elseif key=="jjhd" then
		tabTb ={getlocal("ac_jjhd_tab1"),getlocal("ac_jjhd_tab2")}
		openDialog=acJjhdDialog
		acIconUrl = "new_acJjhd_icon.png"
	elseif key=="cpkz" then
		openDialog=acCpkzDialog
		local vo=acCpkzVoApi:getAcVo()
		tabTb ={getlocal("ac_cpkz_tab1"),getlocal("ac_cpkz_tab2")}
		if vo.appear and vo.appear==2 then
			tabTb ={getlocal("ac_cpkz_tab1_v2"),getlocal("ac_cpkz_tab2")}
			acTitle="activity_cpkz_title_v2"
		end
		print(".....s......",vo.appear,acTitle)
		acIconUrl = "new_Icon_BG.png"
		addIconStr = "new_GoldImage.png"
	elseif key=="anniversary2" then
		openDialog=acAnniversary2Dialog
		tabTb ={getlocal("ac_anniversary2_tab1"),getlocal("ac_anniversary2_tab2"),getlocal("ac_anniversary2_tab3")}
		if G_is3KwanPlat() then
	        --如果是国内
	        acIconUrl = "new_acAnni_icon_cn.png"
	    else
	    	acIconUrl = "new_acAnni_icon_en.png"
	    end
	elseif key=="jpbl" then
		openDialog=acJpblDialog
		acIconUrl = "new_acJpbl_icon.png"
	elseif key=="wsjkh" then
		openDialog=acWsjkhDialog
		tabTb ={getlocal("ac_wsjkh_tab1"),getlocal("ac_wsjkh_tab2"),getlocal("ac_wsjkh_tab3")}
		acIconUrl = "new_acWsjkh_icon.png"
		local vo=acWsjkhVoApi:getAcVo()
		if vo and vo.version == 8 then
			acIconUrl = "new_Icon_BG.png"
			addIconStr = "new_acWsjkh8_icon.png"
			addIconScale = 0.75
		end
		if vo.appear and vo.appear==2 then
			acTitle="activity_wsjkh2_title"
			acIconUrl="new_acWsjkh2_icon.png"
			tabTb ={getlocal("ac_wsjkh_tab1"),getlocal("ac_wsjkh2_tab2"),getlocal("ac_wsjkh_tab3")}
		end
	elseif key=="zjmgc" then
		tabTb ={getlocal("activity_zjmgc_tab1_lb"),getlocal("ac_docksupervisor_tab2")}
		openDialog=acZjmgcDialog
		acIconUrl = "new_aczjmgc_icon.png"
	elseif key=="sgshop" then
		openDialog=acSgshopDialog
		local vo=acSgshopVoApi:getAcVo()
        local vStr=1
        if vo.version and vo.version~=1 then
            vStr=2
        end
        if vo.version==3 or vo.version==4 then
        	acTitle = "activity_sgshop_title_v3"
        else
        	acTitle = "activity_sgshop_title_v"..vStr
        end
        
        tabTb ={getlocal("activity_sgshop_tab1_v"..vStr),getlocal("activity_sgshop_tab2_v"..vStr),getlocal("activity_sgshop_tab3_v"..vStr)}
		acIconUrl = "new_double11_icon.png"
	elseif key=="double112019" then
		openDialog=acDouble112019Dialog
		local vo=acDouble112019VoApi:getAcVo()
        local vStr=1
        if vo.version and vo.version>1 then
			vStr=vo.version
			if vo.version > 2 then
				vStr = 2
			end
        end
		if (vo.appear and vo.appear == 2) or (vo.version and vo.version == 8) or (vo.version and vo.version == 9)then
			vStr = 3
		end
		if vo and (vo.acCfg.appear and vo.acCfg.appear == 3) then
			vStr = 4
		end
    	acTitle, tabTb = acDouble112019VoApi:getAcTitle()
        
		acIconUrl = 'new_blueBg.png'
        addIconStr = 'new_ac_double112019_enterIcon.png'
		addIconScale = 0.8
		if vStr == 4 then
			addIconStr = 'ac_double112022_enterIcon.png'
			addIconScale = 1.0
		end
	elseif key=="thanksgiving" then
		openDialog=acThanksgivingDialog
		acIconUrl = "new_actksgiving_icon.png"
	elseif key=="demining" then
		tabTb ={getlocal("ac_demining_tab1"),getlocal("ac_demining_tab2")}
		openDialog=acDeminingDialog
		acIconUrl = "new_acDeminig_icon.png"
	elseif key=="ghost" then
		tabTb ={getlocal("ac_ghost_tab1"),getlocal("ac_ghost_tab2")}
		openDialog=acGhostDialog
		acIconUrl = "new_acGhost_icon.png"
	elseif key=="sevendays" then
		openDialog=acSevendaysDialog
		acIconUrl = "new_acSevendays_icon.png"
	elseif key=="dresstree" then
		tabTb ={getlocal("ac_dresstree_tab1"),getlocal("ac_dresstree_tab2")}
		openDialog=acDresstreeDialog
		acIconUrl = "new_acDresstree_icon.png"
	elseif key=="snowman" then
		openDialog=acSnowmanDialog
		tabTb ={getlocal("ac_snowman_tab1"),getlocal("ac_snowman_tab2")}
		local version = acSnowmanVoApi:getVersion()
		if version == 1 then
			acIconUrl = "new_acSnowman_icon.png"
		else
			addIconStr = "new_acSnowman_icon_v"..version..".png"
			acIconUrl = "new_Icon_BG.png"
			addIconScale=0.78
		end
	elseif key=="luckybag" then
		local vo=acLuckybagVoApi:getAcVo()
		tabTb ={getlocal("ac_luckybag_tab1"),getlocal("ac_luckybag_tab2")}
		if vo.version and vo.version~=1 then
			acTitle = "activity_luckybag_title_v2"
			tabTb ={getlocal("ac_luckybag_tab1"),getlocal("ac_luckybag_tab2")}
		end
		openDialog=acLuckybagDialog
		acIconUrl = "new_acLuckybag_icon.png"
	elseif key=="armorshop" then
		openDialog=acArmorshopDialog
		tabTb ={getlocal("ac_armorshop_tab1"),getlocal("ac_armorshop_tab2")}
		acIconUrl = "new_acArmorshop_icon.png"
	elseif key=="feedback" then
		openDialog=acFeedbackDialog
		tabTb ={getlocal("activity_feedback_tab1"),getlocal("activity_feedback_tab2")}
		acIconUrl = "new_acFeedback_Icon.png"
	elseif key=="lxxf" then
		openDialog=acLxxfDialog
		acIconUrl = "new_acLxxf_icon.png"
	elseif key=="redbagback" then
		openDialog=acRedbagbackDialog
		acIconUrl = "new_acRedbagback_icon.png"
	elseif key=="hfdz" then
		openDialog=acHfdzDialog
		tabTb ={getlocal("ac_hfdz_tab1"),getlocal("ac_hfdz_tab2")}
		acIconUrl = "new_achfdz_icon.png"
	elseif key=="seadrill" then
		openDialog=acSeadrillDialog
		tabTb ={getlocal("ac_seadrill_tab1"),getlocal("ac_seadrill_tab2")}
		acIconUrl = "new_acSeadrill_icon.png"
	elseif key=="happyday" then
		tabTb ={getlocal("activity_happyday_tab1"),getlocal("activity_happyday_tab2")}
		openDialog=acHappydayDialog
		acIconUrl = "new_acHappyday_Icon.png"
		local version = acHappydayVoApi:getVersion(  )
		if version>1 then
			acTitle="activity_happyday_title_v"..version
			tabTb ={getlocal("activity_happyday_tab1_v"..version),getlocal("activity_happyday_tab2_v"..version)}
			acIconUrl = "new_acHappyday_Icon_v"..version..".png"
		end
	elseif key=="heart" then
		openDialog=acHeartDialog
		acIconUrl = "new_acHeart_icon.png"
	elseif key=="medal" then
		openDialog=acMedalDialog
		acIconUrl = "new_acMedal_icon.png"
	elseif key=="jzxl" then
		tabTb={getlocal("ac_jzxl_tab1"),getlocal("ac_jzxl_tab2")}
		openDialog=acJzxlDialog
		acIconUrl = "new_acJzxl_icon.png"
	elseif key=="bzdh" then
		tabTb ={getlocal("activity_bzdh_tab1"),getlocal("activity_bzdh_tab2")}
		openDialog=acBzdhDialog
		acIconUrl = "new_acBzdh_icon.png"
	elseif key=="germancard" then
		acTitle = "germancard_title"
		openDialog=acGermancardDialog
		acIconUrl = "new_ac_germancard_icon.png"
	elseif key=="jewelfactory" then
		tabTb ={getlocal("ac_jewelfactory_tab1"),getlocal("ac_jewelfactory_tab2")}
		openDialog=acJewelfactoryDialog
		acIconUrl = "new_acJf_icon.png"
	elseif key=="dresshat" then
		openDialog=acDresshatDialog
		tabTb ={getlocal("activity_dresshat_tab1"),getlocal("activity_dresshat_tab2"),getlocal("activity_dresshat_tab3")}
		acIconUrl = "new_acDresshat_icon.png"
		local acVo=acDresshatVoApi:getAcVo()
		if(acVo.appear==2)then
			acTitle = "activity_cjdcj_title"
			tabTb ={getlocal("activity_cjdcj_tab1"),getlocal("activity_cjdcj_tab2"),getlocal("activity_cjdcj_tab3")}
		end
	elseif key=="levelopen" then
		local acVo=acBaijiVoApi:getAcVo()
		if(acVo.version==2)then
			tabTb={getlocal("activity_baiji_tab1_v2"),getlocal("activity_baiji_tab2_v2"),getlocal("activity_baiji_tab3_v2")}
		else
			tabTb={getlocal("activity_baiji_tab1"),getlocal("activity_baiji_tab2"),getlocal("activity_baiji_tab3")}
		end

		acTitle = "activity_baiji_title"
		openDialog=acBaijiDialog
		acIconUrl ="new_ac_baiji_icon.png"
	elseif key=="shoot" then
		tabTb ={getlocal("activity_shoot_tab1"),getlocal("activity_shoot_tab2")}
		openDialog=acShootDialog
		acIconUrl = "new_acShoot_icon.png"
	elseif key=="foolday2018" then
		openDialog=acyurenjieDialog
		tabTb ={getlocal("ac_yurenjie_tab1"),getlocal("ac_yurenjie_tab2"),getlocal("ac_yurenjie_tab3")}
		acIconUrl = "new_ac_yrj_icon.png"
	elseif key=="gemwheel" then
		openDialog=acGemwheelDialog
		acIconUrl = "new_acGemwheel_icon.png"
	elseif key=="safeend" then
		openDialog=acSafeendDialog
		acIconUrl = "new_acSafeend_icon.png"
		tabTb ={getlocal("activity_safeend_tab1"),getlocal("activity_safeend_tab2")}
	elseif key=="concharge" then
		openDialog=acConchargeDialog
		acIconUrl = "new_acConcharge_Icon.png"
	elseif key=="goodsproce" then
		tabTb ={getlocal("activity_goodsproce_tab1"),getlocal("activity_goodsproce_tab2")}
		openDialog=acGoodsproceDialog
		acIconUrl = "new_acGoodsproce_icon.png"
	elseif key=="laborday" then
		openDialog=acLabordayDialog
		acIconUrl = "new_acLaborday_icon.png"
		local version = acLabordayVoApi:getAcVo().cfg
		tabTb ={getlocal("ac_laborday_tab1"),getlocal("ac_laborday_tab2"),getlocal("ac_laborday_tab3")}
		if version and version>1 and version == 2 then
			acTitle="activity_laborday_title_v"..version
			tabTb ={getlocal("ac_laborday_tab1_v"..version),getlocal("ac_laborday_tab2_v"..version),getlocal("ac_laborday_tab3_v"..version)}
		end
	elseif key=="xpzp" then
		openDialog=acXpzpDialog
		acIconUrl = "new_acXpzp_icon.png"
		tabTb ={getlocal("activity_xpzp_tab1"),getlocal("activity_xpzp_tab2")}
	elseif key=="aliencard" then
		openDialog=acAliencardDialog
		acIconUrl = "new_acAliencard_icon.png"
		tabTb ={getlocal("ac_aliencard_tab1"),getlocal("ac_aliencard_tab2"),getlocal("ac_aliencard_tab3")}
	elseif key=="czzj" then
		openDialog=acCzzjDialog
		acIconUrl = "new_acCzzj_icon.png"
		tabTb ={getlocal("activity_czzj_tab1"),getlocal("activity_czzj_tab2")}
	elseif key=="zjdz" then
		openDialog=acZjdzDialog
		acIconUrl = "new_aczjdz_icon.png"
		tabTb ={getlocal("ac_zjdz_tab1"),getlocal("ac_zjdz_tab2")}
	elseif key=="flyskill" then
		openDialog=acFlyskillDialog
		acIconUrl = "new_acFlyskill_icon.png"
		tabTb ={getlocal("activity_flyskill_tab1"),getlocal("activity_flyskill_tab2")}
	elseif key=="ljtscz" then
		openDialog=acLjtsczDialog
		acIconUrl = "new_Icon_BG.png"
	elseif key=="ljczsjb" then
		openDialog=acLjczsjbDialog
		acIconUrl = "new_Icon_BG.png"
	elseif key=="unitepower" then
		openDialog=acUnitepowerDialog
		tabTb ={getlocal("ac_unitepower_tab1"),getlocal("ac_unitepower_tab2"),getlocal("ac_unitepower_tab3")}
		acIconUrl = "new_acup_icon.png"
	elseif key=="dragonboat" then
		openDialog=acDragonboatDialog
		acIconUrl = "new_acDragonboat_icon.png"
		tabTb ={getlocal("activity_dragonboat_tab1"),getlocal("activity_dragonboat_tab2")}
	elseif key=="abjb" then
		openDialog=acAbjbDialog
		acIconUrl = "new_acAbjb_icon.png"
		tabTb ={getlocal("activity_abjb_tab1"),getlocal("activity_abjb_tab2")}
	elseif key=="bsmz" then
		openDialog=acBsmzDialog
		acIconUrl = "new_ac_bsmz_icon.png"
		tabTb ={getlocal("ac_bsmz_tab1"),getlocal("ac_bsmz_tab2")}
	elseif key=="pjdhk" then
		openDialog=acPjdhkDialog
		acIconUrl = "new_acPjdhk_icon.png"
	elseif key=="cpkznew" then
		openDialog=acCpkznewDialog
		acIconUrl = "new_acCpkznew_icon.png"
		tabTb ={getlocal("activity_cpkznew_tab1"),getlocal("activity_cpkznew_tab2")}
	elseif key=="xscz" then
		openDialog=acXsczDialog
		acIconUrl = "new_acxscz_icon.png"
	elseif key=="cleanmirror" then
		openDialog=acCleanmirrorDialog
		acIconUrl = "new_acCleanmirror_icon.png"
		tabTb ={getlocal("activity_cleanmirror_tab1"),getlocal("activity_cleanmirror_tab2")}
	elseif key=="jtzg" then
		openDialog=acJtzgDialog
		acIconUrl = "new_ac_jtzg_icon.png"
		tabTb ={getlocal("ac_jtzg_tab1"),getlocal("ac_jtzg_tab2"),getlocal("ac_jtzg_tab3")}
	elseif key=="fjjnbhjh" then
		openDialog=acFjjnbhjhDialog
		acIconUrl = "new_wawa_icon.png"
		tabTb ={getlocal("activity_fjjnbhjh_tab1"),getlocal("activity_fjjnbhjh_tab2"),getlocal("activity_fjjnbhjh_tab3")}
	elseif key=="bsjy" then
		openDialog=acBsjyDialog
		acIconUrl = "new_acBsjy_icon.png"
		tabTb ={getlocal("activity_bsjy_tab1"),getlocal("activity_bsjy_tab2")}
	elseif key=="chdl" then
		openDialog=acChdlDialog
		acIconUrl = "new_ac_chdl_icon.png"
		tabTb ={getlocal("ac_chdl_tab1"),getlocal("ac_chdl_tab2"),getlocal("ac_chdl_tab3")}
	elseif key=="jxyds" then
		openDialog=acJxydsDialog
		acIconUrl = "new_acJxyds_icon.png"
		tabTb ={getlocal("activity_jxyds_tab1"),getlocal("activity_jxyds_tab2")}
	elseif key=="jhxg" then
		openDialog=acJhxgDialog
		acIconUrl = "new_acJhxg_icon.png"
		tabTb ={getlocal("ac_jhxg_tab1"),getlocal("ac_jhxg_tab2")}
	elseif key=="hyhx" then
		openDialog=acHyhxDialog
		acIconUrl = "new_acHyhx_icon.png"
		tabTb ={getlocal("ac_hyhx_tab1"),getlocal("ac_hyhx_tab2"),getlocal("ac_hyhx_tab3")}
	elseif key=="djjy" then
		openDialog=acDjjyDialog
		acIconUrl = "new_acDjjy_icon.png"
	elseif key=="fqdzz" then
		openDialog=acFqdzzDialog
		local vo=acFqdzzVoApi:getAcVo()
		if vo and vo.appear>1 then
			acTitle="activity_fqdzz"..vo.appear.."_title"
			tabTb ={getlocal("activity_fqdzz"..vo.appear.."_tab1"),getlocal("activity_fqdzz"..vo.appear.."_tab2"),getlocal("activity_fqdzz"..vo.appear.."_tab3")}
			acIconUrl="new_acFqdzz_icon"..vo.appear..".png"
			if vo.appear==4 then
				acIconUrl = "new_blueBg.png"
				addIconStr = "new_acFqdzz_icon"..vo.appear..".png"
				addIconScale=0.8
			end
			if (vo.appear==5) or (vo.appear==6) then
				addIconStr = "new_acFqdzz_icon5.png"
				acIconUrl = "new_blueBg.png"
			end
			if vo.appear==7 then
				addIconStr = "new_acFqdzz_icon7.png"
				acIconUrl = "new_blueBg.png"
			end
		else
			acTitle="activity_fqdzz_title"
			tabTb ={getlocal("activity_fqdzz_tab1"),getlocal("activity_fqdzz_tab2"),getlocal("activity_fqdzz_tab3")}
			acIconUrl = "new_acFqdzz_icon.png"
		end
		
	elseif key=="gsgc" then
		openDialog=acGsgcDialog
		acIconUrl = "new_acGsgc_icon.png"
		local version = acGsgcVoApi:getVersion()
		local tabTbStr1 = "activity_gsgc_tab1"
		local tabTbStr2 = "activity_gsgc_tab2"
		if version>1 then
			acIconUrl = "new_Icon_BG.png"
			acTitle = "activity_gsgc_title_v"..version
			addIconStr = "new_acGsgc_icon_v"..version..".png"
			tabTbStr1 = "activity_gsgc_tab1_v"..version
			tabTbStr2 = "activity_gsgc_tab2_v"..version
			addIconScale=0.76
		end
		tabTb ={getlocal(tabTbStr1),getlocal(tabTbStr2)}
	elseif key=="tyczsd" then
		openDialog=acTyczsdDialog
		acIconUrl = "new_acTyczsd_icon.png"
		tabTb ={getlocal("activity_tyczsd_tab1"),getlocal("activity_tyczsd_tab2")}
	elseif key=="jqqf" then
		openDialog=acJqqfDialog
		acIconUrl = "new_acjjqf_icon.png"
		tabTb ={getlocal("ac_jqqf_tab1"),getlocal("ac_jqqf_tab2"),getlocal("ac_jqqf_tab3")}
		local acVo=acJqqfVoApi:getAcVo()
		if acVo and acVo.appear and acVo.appear > 1 then
			acIconUrl = "new_Icon_BG.png"
			addIconStr = "new_acjjqf_icon_v"..acVo.appear..".png"
			addIconScale=0.8
		end
	elseif key=="yxclt" then
		openDialog=acYxcltDialog
		acIconUrl = "new_acYxclt_icon.png"
		tabTb ={getlocal("activity_yxclt_tab1"),getlocal("activity_yxclt_tab2")}
	elseif key=="qflx2018" then
		openDialog=acQflx2018Dialog
		tabTb ={getlocal("ac_qflx2018_tab1"),getlocal("ac_qflx2018_tab2")}

		local tankIdStr = acQflx2018VoApi:getAllTankId()[1]
		local tankId=(tonumber(tankIdStr) or tonumber(RemoveFirstChar(tankIdStr)))
		local iconUrl = tankCfg[tankId].icon
		acIconUrl = iconUrl or "new_IconT99.png"
	elseif key=="nationalday2018" then
		openDialog=acNationalday2018Dialog
		acIconUrl = "new_acNationalday2018_icon.png"
		tabTb ={getlocal("ac_nationalday2018_tab1"),getlocal("ac_nationalday2018_tab2"),getlocal("ac_nationalday2018_tab3")}
		local appear = acNationalday2018VoApi:getAppear()
		if appear > 1 then
			acIconUrl = "new_blueBg.png"
			addIconStr = "new_acNationalday2018_enterIcon_v"..appear..".png"
		end
    elseif key == "VIPlb" then
        openDialog = acVIPlbDialog
        acIconUrl = "new_acVIPlb_icon.png"
	elseif key=="luckcard2018" then
		acLuckcard2018VoApi:setActiveName(key)
		acIconUrl = acLuckcard2018VoApi:getBigRewardTb(key).pic
		tabTb ={getlocal("ac_luckcard2018_tab1"),getlocal("ac_luckcard2018_tab2")}
		openDialog=acLuckcard2018FrameDialog:new()
		isNew = true
    elseif key=="pdd" then
        openDialog=acPddDialog
		acIconUrl = "new_acPdd_icon.png"
		tabTb ={getlocal("activity_pdd_tab1"),getlocal("activity_pdd_tab2")}
    elseif key=="double112018" then
		openDialog=acDouble112018Dialog
		local vo=acDouble112018VoApi:getAcVo()
        acTitle = "ac_double112018_title"
        tabTb ={getlocal("ac_double112018_tab1"),getlocal("ac_double112018_tab2"),getlocal("ac_double112018_tab3")}
		acIconUrl = "new_acSgshop_icon2.png"
    elseif key=="zjbjd" then
		openDialog=acZjbjdDialog
		acIconUrl = "new_acZjbjd_icon.png"
		tabTb ={getlocal("activity_zjbjd_tab1"),getlocal("activity_zjbjd_tab2")}
	elseif key=="zjsd" then
        openDialog=acZjsdDialog
		acIconUrl = "new_acZjsd_icon.png"
		tabTb ={getlocal("activity_zjsd_tab1"),getlocal("activity_zjsd_tab2")}
	elseif key=="hljf" then
		acIconUrl = "new_ac_hljf_icon.png"
		tabTb ={getlocal("ac_hljf_tab1"),getlocal("ac_hljf_tab2")}
		openDialog=acHljfDialog:new()
		isNew = true
	elseif key=="jrhd" then
		openDialog=acJrhdDialog
		acIconUrl = "new_ac_jrhd_icon.png"
		tabTb ={getlocal("ac_jrhd_tab1"),getlocal("ac_jrhd_tab2"),getlocal("ac_jrhd_tab3")}
	elseif key=="jtzksd" then
		acIconUrl = "new_acjtzksd_icon.png"
		tabTb ={getlocal("ac_jtzksd_tab1"),getlocal("ac_jtzksd_tab2")}
		openDialog=acjtzksdDialog:new()
		isNew = true
	elseif key=="gejpt" then
		local acVo=acGejptVoApi:getAcVo()
		openDialog=acGejptDialog:new()
		isNew = true
		acTitle="activity_v".. acVo.appear .. "_gejpt_title"
		tabTb ={getlocal("activity_v".. acVo.appear .. "_gejpt_tab1"),getlocal("activity_v".. acVo.appear .. "_gejpt_tab2"),getlocal("activity_v".. acVo.appear .. "_gejpt_tab3")}
		acIconUrl="new_acGejpt_icon_".. acVo.appear ..".png"
	elseif key=="mlqk" then
		openDialog=acMlqkDialog
		acIconUrl = "new_ac_mlqk_icon.png"
		tabTb ={getlocal("ac_mlqk_tab1"),getlocal("ac_mlqk_tab2")}
	elseif key=="xyjl" then
		acIconUrl = "new_acXyjl_icon.png"
		tabTb ={getlocal("activity_xyjl_tab1"),getlocal("activity_xyjl_tab2")}
		openDialog=acXyjlDialog:new()
		isNew = true
	elseif key=="sdrl" then
		acIconUrl = "new_acSdrl_icon.png"
		tabTb ={getlocal("activity_sdrl_tab1"),getlocal("activity_sdrl_tab2"),getlocal("activity_sdrl_tab3")}
		openDialog=acSdrlDialog:new()
		isNew = true
	elseif key=="cztg" then
		acIconUrl = "new_acCztg_icon.png"
		tabTb ={getlocal("activity_cztg_tab1"),getlocal("activity_cztg_tab2")}
		local vo=acCztgVoApi:getAcVo()
		if(vo.aliExist==2)then
			tabTb = {}
		end
		openDialog=acCztgDialog:new()
		isNew = true
	elseif key=="vipkh" then
		-- acIconUrl = "new_acVipkh_icon.png"
		acIconUrl = "new_Icon_BG.png"
		addIconStr = "new_GoldImage.png"
		openDialog=acVipkhDialog:new()
		isNew = true
	elseif key=="lphm" then
		acIconUrl = "new_ac_lphm_icon.png"
		tabTb ={getlocal("ac_lphm_tab1"),getlocal("ac_lphm_tab2")}
		openDialog=acLphmDialog:new()
		isNew = true
	elseif key=="fzjk" then
		openDialog=acFzjkDialog
		acIconUrl = "new_Icon_BG.png"
		addIconStr = "new_acFzjk_icon.png"
		addIconScale=0.7
	elseif key=="sccz" then
		acIconUrl = "new_acDjjy_icon.png"
		openDialog=acScczDialog:new()
		isNew = true
	elseif key=="bjbz" then
		acIconUrl = "new_acBjbz_icon.png"
		tabTb ={getlocal("activity_bjbz_tab1"),getlocal("activity_bjbz_tab2"),getlocal("activity_bjbz_tab3")}
		openDialog=acBjbzDialog:new()
		isNew = true
	elseif key=="zbxljj" then
		acIconUrl = "new_acZbxljj_icon.png"
		openDialog=acZbxljjDialog:new()
		isNew = true
	elseif key=="jhsr" then
		acIconUrl = "new_acjhsr_icon.png"
		tabTb ={getlocal("ac_jhsr_tab1"),getlocal("ac_jhsr_tab2")}
		openDialog=acJhsrDialog:new()
		isNew = true
	elseif key=="nhsc" then
		acIconUrl = "new_acNhsc_icon.png"
		local acVo=acNhscVoApi:getAcVo()
		acTitle="activity_v".. acVo.appear .. "_nhsc_title"
		tabTb ={getlocal("activity_v".. acVo.appear .."_nhsc_tab1"),getlocal("activity_v".. acVo.appear .."_nhsc_tab2")}
		openDialog=acNhscDialog:new()
		isNew = true
	elseif key=="zysc" then
		acIconUrl = "new_ac_zysc_icon.png"
		openDialog=acZyscDialog:new()
		isNew = true
	elseif key=="armamentsUpdate1" or key=="armamentsUpdate2" then
		acTitle="activity_armamentsUpdate_title"
		acIconUrl = acArmamentsUpdateVoApi:getNeedCfg().shipIcon
		openDialog=acArmamentsUpdateDialog1:new()
		isNew = true
	elseif key=="qgjz" then
		acIconUrl = "new_ac_qgjz_icon.png"
		tabTb ={getlocal("ac_qgjz_tab1"),getlocal("ac_qgjz_tab2")}
		openDialog=acQgjzDialog:new()
		isNew = true
		local vo=acQgjzVoApi:getAcVo()
		if vo and vo.appear and vo.appear>1 then
			acIconUrl = "new_ac_qgjz_icon_v"..vo.appear..".png"
			if vo.appear == 3 then
				acIconUrl = "new_ac_qgjz_icon.png"
			elseif vo.appear == 5 then
				acIconUrl = "new_ac_qgjz_icon_v4.png"
			end
			local titleVer = vo.appear
			if vo.appear == 6 then
				titleVer = 5
			end
			acTitle="activity_qgjz_title_v"..titleVer
			tabTb ={getlocal("ac_qgjz_tab1_v"..titleVer),getlocal("ac_qgjz_tab2_v"..titleVer)}
		end
	elseif key=="hlddp" then
		acIconUrl = "new_achlddp_icon.png"
		local vo = acHlddpVoApi:getAcVo()
		tabTb ={getlocal("ac_hlddp_tab1"),getlocal("ac_hlddp_tab2")}
		if vo and vo.version == 2 then
			acIconUrl = 'blueBg.png'
			addIconStr = "achlddp_icon_v2.png"
			tabTb ={getlocal("ac_hlddp_tab1_v2"),getlocal("ac_hlddp_tab2")}
			acTitle="activity_hlddp_title_v2"
		end
		openDialog=acHlddpDialog:new()
		isNew = true
	elseif key=="smpm" then
		local cfg=acSmpmVoApi:getAcVo().acCfg
		acIconUrl = "new_acSmpm_icon_v"..cfg.appear..".png"
		local vo=acSmpmVoApi:getAcVo()
		tabTb ={getlocal("ac_smpm_tab1_v"..vo.acCfg.appear),getlocal("ac_smpm_tab2")}
		openDialog=acSmpmDialog:new()
		isNew = true
	elseif key=="hzdl" then
		acIconUrl = "new_ac_hzdl_icon.png"
		tabTb ={getlocal("ac_hzdl_tab1"),getlocal("ac_hzdl_tab2")}
		local vo=acHzdlVoApi:getAcVo()
		if vo and vo.version and (vo.version == 3 or vo.version == 4)then
			acTitle="activity_hzdl_title_v2"
			tabTb ={getlocal("ac_hzdl_tab1_v2"),getlocal("ac_hzdl_tab2")}
		end
		openDialog=acHzdlDialog:new()
		isNew = true
	elseif key=="xhlb" then
		acIconUrl = "new_ac_xhlb_icon.png"
		openDialog=acXhlbDialog:new()
		isNew = true
	elseif key=="pfzm" then
		acIconUrl = "new_Icon_BG.png"
		addIconScale=0.8
		addIconStr = "new_ac_pfzm_item_icon1.png"
		tabTb ={getlocal("ac_pfzm_tab1"),getlocal("ac_pfzm_tab2")}
		openDialog=acPfzmDialog:new()
		isNew = true

		local vo=acPfzmVoApi:getAcVo()
		if vo and vo.appear and vo.appear>1 then
			acTitle="activity_pfzm_title_v"..vo.appear
			if vo.appear==5 then
				addIconStr = "news_ac_pfzm_item_icon5.png"
			elseif vo.appear == 3 then
				addIconStr = "ac_pfzm_item_icon3_new.png"
			elseif vo.appear<7 then
				addIconStr = "new_ac_pfzm_icon"..vo.appear..".png"
			elseif vo.appear == 7 then
				acIconUrl = "new_Icon_BG.png"
				addIconScale=0.78
				addIconStr = "new_ac_pfzm_enterIcon_7.png"
			elseif vo.appear == 9 then
				acIconUrl = "new_Icon_BG.png"
				addIconScale=0.78
				addIconStr = "ac_pfzm_enter_icon84.png"
			elseif vo.appear == 12 then
				acIconUrl = "new_orangeBg.png"
				addIconStr = "new_icon_base_skin_127.png"
			elseif vo.appear == 13 then
				acIconUrl = 'new_blueBg.png'
				addIconStr = 'new_ac_pfzm_enterIcon_13.png'
				addIconScale = 1
			elseif vo.appear == 14 then
				acIconUrl = 'new_blueBg.png'
				addIconStr = 'new_icon_base_skin_130.png'
				addIconScale = 0.8
			elseif vo.appear == 15 then
				acIconUrl = 'new_orangeBg.png'
				addIconStr = 'new_icon_base_skin_131.png'
				addIconScale = 0.9
			elseif vo.appear == 17 then
				addIconStr = 'ac_pfzm_enter_icon17.png'
			elseif vo.appear == 19 then
				addIconStr = 'ac_pfzm_enter_icon19.png'
			elseif vo.appear == 20 then
				addIconStr = 'ac_pfzm_enter_icon20.png'
			elseif vo.appear == 21 then
				addIconStr = 'ac_pfzm_enter_icon21.png'
			elseif vo.appear == 22 then
				acTitle = 'activity_pfzm_title_v22'
				addIconStr = 'ac_pfzm_enter_icon22.png'
			elseif vo.appear == 23 then
				acTitle = 'activity_pfzm_title_v23'
				addIconStr = 'ac_pfzm_enter_icon23.png'
			elseif vo.version == 32 then
				acTitle = 'activity_pfzm_title_v18_1'
				addIconStr = 'icon_cmdc_skin_134.png'
			elseif vo.version == 33 then
				acTitle = 'activity_pfzm_title_v18_2'
				addIconStr = 'icon_cmdc_skin_134.png'
			elseif vo.version == 38  or vo.version == 39 then
				acTitle = 'activity_pfzm_title_v18_2'
				addIconStr = 'icon_cmdc_skin_134.png'
			elseif vo.appear == 24 then
				acTitle = 'activity_pfzm_title_v24'
				addIconStr = 'icon_cmdc_skin_140.png'
			elseif vo.appear == 25 then
				acTitle = 'activity_pfzm_title_v25'
				addIconStr = 'ac_pfzm_enter_icon25.png'
			elseif vo.appear == 26 then
				acTitle = 'activity_pfzm_title_v26'
				addIconStr = 'ac_pfzm_enter_icon26.png'
			elseif vo.appear == 27 then
				acTitle = 'activity_pfzm_title_v27'
				addIconStr = 'ac_pfzm_enter_icon27.png'
			elseif vo.appear == 28 then
				acTitle = 'activity_pfzm_title_v28'
				addIconStr = 'ac_pfzm_enter_icon28.png'
			elseif vo.appear == 29 then
				acTitle = 'activity_pfzm_title_v29'
				addIconStr = 'icon_base_skin_145.png'
			elseif vo.appear == 30 then
				acTitle = 'activity_pfzm_title_v30'
				addIconStr = 'icon_base_skin_146.png'
			elseif vo.appear == 31 then
				acTitle = 'activity_pfzm_title_v31'
				addIconStr = 'icon_base_skin_147.png'
			elseif vo.appear == 32 then
				acTitle = 'activity_pfzm_title_v32'
				addIconStr = 'icon_base_skin_149.png'
			elseif vo.appear == 33 then
				acTitle = 'activity_pfzm_title_v33'
				addIconStr = 'icon_base_skin_150.png'
			elseif vo.appear == 34 then
				addIconStr = 'ac_pfzm_enter_icon34.png'
			elseif vo.appear == 38 then
				addIconStr = 'icon_base_skin_156.png'
			else
				addIconStr = "new_ac_pfzm_item_icon"..vo.appear..".png"
			end
			tabTb ={getlocal("ac_pfzm_tab1_v"..vo.appear),getlocal("ac_pfzm_tab2_v"..vo.appear)}
			if vo and vo.appear >= 34 then
				acTitle = 'activity_pfzm_title_v'..vo.appear
				tabTb ={getlocal("ac_pfzm_tab1_v33"),getlocal("ac_pfzm_tab2_v33")}
			end
		end
	elseif key=="nlgc" then
		acIconUrl = "new_Icon_BG.png"
		addIconStr = "new_ac_nlgc_icon.png"
		addIconScale=0.8
		tabTb ={getlocal("ac_nlgc_tab1"),getlocal("ac_nlgc_tab2")}
		openDialog=acNlgcDialog:new()
		isNew = true
	elseif key=="xuyuanlu" then
		local acVo=acXuyuanluVoApi:getAcVo()
		if acVo.version == nil or acVo.version == 1 then
			acIconUrl = "blueBg.png"
		elseif acVo.version == 2 then
			acIconUrl = "new_Icon_BG.png"
			addIconStr = "new_WishingStove.png"
			addIconScale=0.15
		end

		if acVo.version and acVo.version==3 then
			openDialog = acXuyuanluDialog2:new()
		else
			tabTb ={getlocal("activity_xuyuanlu_goldTitle"),getlocal("activity_xuyuanlu_propTitle")}
			openDialog = acXuyuanluDialog:new()
		end
		isNew = true
	elseif key=="jjzz" then
		acIconUrl = "new_Icon_BG.png"
		addIconStr = "new_ac_jjzz_icon.png"
		addIconScale=0.8
		openDialog=acJjzzDialog:new()
		isNew = true
	elseif key=="hqwy" then
		acIconUrl = "new_blueBg.png"
		addIconStr = "new_achdwy_icon.png"
		openDialog=acHqwyDialog:new()
		isNew = true

		local vo=activityVoApi:getActivityVo("hqwy")
        if vo and vo.version and (vo.version==3 or vo.version==5 or vo.version==7 or vo.version==8 or vo.version == 12 or vo.version == 10 or vo.version == 13 or vo.version == 14 or vo.version == 15 or vo.version == 16 or vo.version == 17 or vo.version == 18 or vo.version == 20 or vo.version == 21 or vo.version == 22 or vo.version == 23 or vo.version == 24 or vo.version == 25) then
            acTitle=getlocal("activity_hqwy_title_v2")
        elseif vo and vo.version and vo.version==4 then
        	acTitle=getlocal("activity_hqwy_title_v3")
		elseif vo and vo.version and vo.version==9 then
        	acTitle=getlocal("activity_hqwy_title_v4")
		elseif vo and vo.version and vo.version==11 then
        	acTitle=getlocal("activity_hqwy_title_v2")
		elseif vo and vo.version and vo.version == 19 then
			addIconStr = "new_achdwy_icon_v2.png"
			acTitle=getlocal("activity_hqwy_title_v5")
        end
	elseif key=="cwdfs" then
		acIconUrl = "new_blueBg.png"
		addIconStr = "new_accwdfs_icon.png"
		local vo=activityVoApi:getActivityVo("cwdfs")
		if vo and vo.version == 4 then
			acTitle = getlocal("activity_cwdfs_v4_title")
		end
		openDialog=acCwdfsDialog:new()
		isNew = true
	elseif key=="xpdh" then
		acIconUrl = "new_blueBg.png"
		local spItem = acXpdhVoApi:getSpecialPropCfg()
		if spItem then
			addIconStr = spItem.pic
		else
			addIconStr = "new_giftBox.png"
		end
		local version = acXpdhVoApi:getVersion()
		local types = acXpdhVoApi:getTypes()
		if types == 1 then
			if version >  1 then
                tabTb ={getlocal("activity_xpdh_sub1_v"..version),getlocal("activity_xpdh_sub2_v"..version)}
			    acTitle= acTitle.."_v"..version
			else
				tabTb ={getlocal("activity_xpdh_sub1"),getlocal("activity_xpdh_sub2")}
			end
		else
			if version >  1 then
                acTitle= acTitle.."_"..types.."_v"..version
				tabTb ={getlocal("activity_xpdh_sub1".."_"..types.."_v"..version),getlocal("activity_xpdh_sub2".."_"..types.."_v"..version)}
			else
				acTitle= acTitle.."_"..types
				tabTb ={getlocal("activity_xpdh_sub1".."_"..types),getlocal("activity_xpdh_sub2".."_"..types)}
		    end
		end
		openDialog=acXpdhDialog:new()
		isNew = true
	elseif key=="syzs" then
		acIconUrl = "new_blueBg.png"
		addIconStr = "new_ac_syzs_item.png"
		openDialog=acSyzsDialog:new()
		isNew = true
	elseif key=="yhhz" then
		acIconUrl = "new_blueBg.png"
		addIconStr = "new_ac_yhhz_icon.png"
		tabTb ={getlocal("ac_yhhz_tab1"),getlocal("ac_yhhz_tab2")}
		openDialog=acYhhzDialog:new()
		isNew = true
	elseif key=="hdlz" then
		acIconUrl = "new_blueBg.png"
		addIconStr = "new_ac_hdlz_icon.png"
		tabTb ={getlocal("ac_hdlz_tab1"),getlocal("ac_hdlz_tab2")}
		openDialog=acHdlzDialog:new()
		isNew = true
		local vo=acHdlzVoApi:getAcVo()
		if vo and vo.appear and vo.appear>1 then
			addIconStr = "new_ac_hdlz_icon_v"..vo.appear..".png"
			acTitle=getlocal("activity_hdlz_title_v"..vo.appear)
			tabTb ={getlocal("ac_hdlz_tab1_v"..vo.appear),getlocal("ac_hdlz_tab2_v"..vo.appear)}
		end
	elseif key=="zjzb" then
		acIconUrl = "new_blueBg.png"
		addIconStr = "new_ac_zjzb_icon.png"
		tabTb ={getlocal("ac_zjzb_tab1"),getlocal("ac_zjzb_tab2")}
		openDialog=acZjzbDialog:new()
		isNew = true
    elseif key=='xrqd' then
        acIconUrl = 'new_blueBg.png'
        addIconStr = 'new_acXrqd_icon.png'
        openDialog=acXrqdDialog:new()
		isNew = true
        tabTb ={getlocal('ac_xrqd_tab1'),getlocal('ac_xrqd_tab2'),getlocal('ac_xrqd_tab3')}
    elseif key=='pjzz' then
		local vo=acPjzzVoApi:getAcVo()
		if vo.version >= 6 then
			acTitle = "activity_pjzz_title_c6"
		end
        acIconUrl = 'new_blueBg.png'
        addIconStr = 'new_acpjzz_icon.png'
        addIconScale = 0.6667
        openDialog=acPjzzDialog:new()
		isNew = true
    elseif key=='siren' then
        acIconUrl = 'new_blueBg.png'
        addIconStr = 'new_ac_siren_icon.png'
        openDialog=acSirenDialog:new()
		isNew = true
    elseif key=='zglb' then
        acIconUrl = 'new_blueBg.png'
        addIconStr = 'new_ac_zglb_icon.png'
        openDialog=acZglbDialog:new()
		isNew = true
    elseif key=='wlh' then
        acIconUrl = 'new_blueBg.png'
        addIconStr = 'new_ac_wlh_icon.png'
        openDialog=acWlhDialog:new()
		isNew = true
        tabTb ={getlocal('ac_wlh_tab1'),getlocal('ac_wlh_tab2')}

        local vo=acWlhVoApi:getAcVo()
		if vo and vo.appear and vo.appear>1 then
			acTitle="activity_wlh_title_v"..vo.appear
			if vo.appear==2 then
				addIconStr = "new_ac_hdlz_icon.png"
			else
				addIconStr = "new_ac_pfzm_icon"..vo.appear..".png"
			end
			tabTb ={getlocal("ac_wlh_tab1_v"..vo.appear),getlocal("ac_wlh_tab2")}
		end
    elseif key=='jtczyl' then
        acIconUrl = 'new_blueBg.png'
        addIconStr = 'new_ac_jtczyl_icon.png'
        openDialog=acJtczylDialog:new()
		isNew = true
        tabTb ={getlocal('ac_jtczyl_tab1'),getlocal('ac_jtczyl_tab2'),getlocal('ac_jtczyl_tab3')}
	elseif key=="zlhk" then
		local vo=acZlhkVoApi:getAcVo()
		acIconUrl = 'new_blueBg.png'
        addIconStr = 'new_acZlhk_boxIcon.png'
        addIconScale = 0.8
		openDialog = acZlhkDialog:new()
		isNew = true
		tabTb ={getlocal('ac_zlhk_tab1'),getlocal('ac_zlhk_tab2')}
		if vo and vo.version and vo.version>1 then
			acTitle="activity_zlhk_title_v"..vo.version
			tabTb ={getlocal("ac_zlhk_tab1_v"..vo.version),getlocal("ac_zlhk_tab2_v"..vo.version)}
		end
	elseif key=="wlzcm" then
		acIconUrl = 'new_blueBg.png'
        addIconStr = 'new_ac_wlzcm_icon.png'
        openDialog=acWlzcmDialog:new()
		isNew = true
	elseif key=="wnxp" then
		acIconUrl = 'new_blueBg.png'
        addIconStr = 'new_acwnxp_rect_1.png'
        addIconScale = 0.35
		openDialog = acWnxpDialog:new()
		isNew = true
		tabTb ={getlocal('ac_wnxp_tab1'),getlocal('ac_wnxp_tab2')}
		local vo=acWnxpVoApi:getAcVo()
		if vo and vo.appear and (vo.appear>=9) then  --万能芯片 机甲界面
			require "luascript/script/game/scene/gamedialog/activityAndNote/acWnxpJJDialog"
			openDialog = acWnxpJJDialog:new()
		else
			openDialog = acWnxpDialog:new()
		end
		if vo and vo.appear and vo.appear>1 then
			local appear = vo.appear
			if vo.appear == 4 or vo.appear == 6 or  vo.appear == 7 then
				appear = 3
			end

			addIconStr = 'new_acwnxp_icon_v'..vo.appear..'.png'
			addIconScale = 1
			acTitle="activity_wnxp_title_v"..appear
			tabTb ={getlocal('ac_wnxp_tab1_v'..appear),getlocal('ac_wnxp_tab2_v'..appear)}

			if vo.appear == 5 then
				addIconStr = 'new_acwnxp_rect_1.png'
				addIconScale = 0.35
				acTitle="activity_wnxp_title_v"..vo.appear
				tabTb ={getlocal('ac_wnxp_tab1_v'..vo.appear),getlocal('ac_wnxp_tab2_v'..vo.appear)}	
			end
		end
	elseif key=="jbtb" then
		local appear = acJbtbVoApi:getAppear()
		acIconUrl = "new_blueBg.png"
		addIconStr = "new_acjbtb_enterIcon_v"..appear..".png"
        -- addIconScale = 0.8
		openDialog = acJbtbDialog:new()
		isNew = true
		acTitle="acjbtb_title_v"..appear
	elseif key=="sqhx" then
		acIconUrl = 'new_acsqhx_icon.png'
        openDialog=acSqhxDialog:new()
		isNew = true
    elseif key=="ypgf" then
		acIconUrl = 'new_blueBg.png'
        addIconStr = 'new_ac_ypgf_enter.png'
        openDialog=acYpgfDialog:new()
		isNew = true
        local vo=acYpgfVoApi:getAcVo()
		if vo and vo.version then
			acTitle="ac_ypgf_title_v"..vo.version
		end
	elseif key=="sjhx" then
		acIconUrl = "new_blueBg.png"
        addIconStr = "new_ac_sjhx_enterIcon.png"
        openDialog=acSjhxDialog:new()
		isNew = true
    elseif key=="nyx" then
    	acIconUrl = "new_blueBg.png"
    	addIconStr = "new_ac_nyx_enterIcon.png"
		openDialog = acNyxDialog
		local vo=acNyxVoApi:getAcVo()
		if vo and vo.version > 1 then
			addIconStr = "new_ac_nyx_enterIcon_v"..vo.version..".png"
			openDialog = acNyxDialog_v2
			acTitle="activity_nyx_title_v"..vo.version
		end
	elseif key=="nszb" then
    	acIconUrl = "new_blueBg.png"
    	addIconStr = "new_acNszb_enterIcon.png"
    	openDialog = acNszbDialog
		tabTb={getlocal("ac_nszb_tab1"),getlocal("ac_nszb_tab2")}
		local vo = acNszbVoApi:getAcVo()
		if vo and vo.cfgIndex >= 2 then
			acTitle="activity_nszb_title_v2"
			tabTb={getlocal("ac_nszb_tab1_v2"),getlocal("ac_nszb_tab2")}
		end
	elseif key=="cwzs" then
    	acIconUrl = "new_blueBg.png"
    	addIconStr = "ac_cwzs_icon.png"
    	openDialog = acCwzsDialog
		tabTb={getlocal("ac_cwzs_tab1_v1"),getlocal("ac_cwzs_tab2_v1")}
		acTitle="ac_cwzs_title_v1"
    elseif key=="tzdh" then
    	acIconUrl = "new_blueBg.png"
    	addIconStr = "new_propIcon_p5863.png"
    	openDialog = acTzdhDialog
    	local vo=acTzdhVoApi:getAcVo()
		if vo and vo.version and vo.version>1 then
			addIconStr = "new_actzdh_icon_v"..vo.version..".png"
			acTitle="activity_tzdh_title_v"..vo.version
			if vo.version == 3 then
				addIconScale = 0.67
			end
		end
    elseif string.find(key, "jblb") ~= nil then
    	acIconUrl = "new_blueBg.png"
    	local acId = tonumber(string.sub(key,6))
    	local enterIndex = acJblbVoApi:getEnterIndex(acId)
        addIconStr = "new_ac_jblb_enterIcon"..enterIndex..".png"
        openDialog = acJblbDialog
        acTitle = acJblbVoApi:getAcTitle(acId)
    elseif key=='fgtx' then
		local acVo = acFgtxVoApi:getAcVo()
		if acVo.version == nil or acVo.version == 1 then
			addIconStr = 'new_ac_fgtx_icon.png'
			openDialog=acFgtxDialog:new()
		elseif acVo.version == 2 then
			acTitle="activity_fgtx_title_v2"
			addIconStr = 'new_ac_fgtx_icon_v2.png'
			openDialog=acFgtxDialogV2:new()
		end

		isNew = true
    elseif key=='qhpd' then
        local vo=acQhpdVoApi:getAcVo()
		if vo and vo.version>1 then
			acTitle="activity_qhpd_title_v"..vo.version
			if vo.version == 3 then
				acTitle="activity_qhpd_title_v2"
			end
			if vo.version == 6 then
				acTitle="activity_qhpd_title_v5"
			end
		end
        addIconStr = 'new_ac_qhpd_icon.png'
        openDialog=acQhpdDialog:new()
		isNew = true
    elseif key=='ycy' then
        addIconStr = "new_acYcy_icon.png"
        openDialog = acYcyDialog
        acTitle = getlocal("acYcy_title")
		tabTb = {getlocal("acYcy_tab1"),getlocal("acYcy_tab2"),getlocal("acYcy_tab3"),}
		local acVo = acYcyVoApi:getAcVo()
		if acVo and acVo.version and acVo.version > 1 then
			addIconStr = "new_acYcy_v"..acVo.version.."_icon.png"
			acTitle = getlocal("acYcy_title_v"..acVo.version)
			tabTb = {getlocal("acYcy_tab1_v"..acVo.version),getlocal("acYcy_tab2_v"..acVo.version),getlocal("acYcy_tab3_v"..acVo.version),}
		end
    elseif key=='qshy' then
        acIconUrl = 'new_blueBg.png'
        addIconStr = 'new_qshy_icon.png'
        openDialog=acQshyDialog:new()
		isNew = true
        tabTb ={getlocal('ac_qshy_tab1'),getlocal('ac_qshy_tab2'),getlocal('ac_qshy_tab3')}
    elseif key=='fgql' then
        acIconUrl = 'new_blueBg.png'
        addIconStr = 'new_acFgql_icon.png'
        openDialog=acFgqlDialog:new()
		isNew = true
        tabTb ={getlocal('ac_fgql_tab1'),getlocal('ac_fgql_tab2')}
    elseif key=='cypw' then
        acIconUrl = 'new_blueBg.png'
        addIconStr = 'new_ac_cypw_enterIcon.png'
        openDialog=acCypwDialog:new()
		isNew = true
        tabTb ={getlocal('ac_cypw_tab1'),getlocal('ac_cypw_tab2')}
    elseif key=='aiyf' then
        acIconUrl = 'new_blueBg.png'
        addIconStr = 'new_acAiyf_icon.png'
        openDialog=acAiyfDialog:new()
		isNew = true
    elseif key=='hhjj' then
        acIconUrl = 'new_blueBg.png'
        addIconStr = 'new_acHhjj_icon.png'
		isNew = true
		local acVo=acHhjjVoApi:getAcVo()
		if acVo.version and acVo.version==2 then
			acTitle = getlocal("activity_hhjj_title_v5")
			openDialog = acHhjjDialog_v2:new()
		else
			openDialog=acHhjjDialog:new()
		end
    elseif key=='ainlt' then
        acIconUrl = 'new_blueBg.png'
        addIconStr = 'new_ac_ainlt_icon.png'
        openDialog=acAinltDialog:new()
		isNew = true
        tabTb ={getlocal('ac_ainlt_tab1'),getlocal('ac_ainlt_tab2'),getlocal('ac_ainlt_tab3')}
    elseif key=='jzzz' then
        acIconUrl = 'new_blueBg.png'
        addIconStr = 'new_ac_jzzz_icon.png'
        openDialog=acJzzzDialog:new()
		isNew = true
        tabTb ={getlocal('ac_jzzz_tab1'),getlocal('ac_jzzz_tab2')}
    elseif key=='wnmh' then
        acIconUrl = 'new_blueBg.png'
        addIconStr = 'new_acWnmh_icon.png'
		openDialog=acWnmhDialog:new()
		isNew = true
		local vo=acWnmhVoApi:getAcVo()
		if vo and vo.version and vo.version>1 then
			addIconStr = "new_acWnmh_icon_v"..vo.version..".png"
			acTitle=getlocal("activity_wnmh_title_v"..vo.version)
			if vo.version == 3 then
				openDialog=acWnmhDialog_v3:new()
			end
		end
    elseif key=='hgwj' then
        acIconUrl = 'new_blueBg.png'
        addIconStr = 'new_ac_hgwj_icon.png'
        openDialog=acHgwjDialog:new()
		isNew = true
    elseif key=='zcrw' then
        acIconUrl = 'new_blueBg.png'
        addIconStr = 'new_ac_zcrw_icon.png'
        openDialog=acZcrwDialog:new()
		isNew = true
    elseif key=='tbdzz' then
        acIconUrl = 'new_blueBg.png'
        addIconStr = 'new_ac_tbdzz_icon.png'
        openDialog=acTbdzzDialog:new()
		isNew = true
		tabTb ={getlocal('ac_tbdzz_tab1'),getlocal('ac_tbdzz_tab2')}
		local vo=acTbdzzVoApi:getAcVo()
		if vo and vo.appear and vo.appear == 2 then
			acTitle=getlocal("activity_tbdzz_title_v"..vo.appear)
			tabTb ={getlocal("ac_tbdzz_tab1_v"..vo.appear),getlocal("ac_tbdzz_tab2_v"..vo.appear)}
		elseif vo and vo.appear and vo.appear == 3 then
			acTitle=getlocal("activity_tbdzz_title_v"..vo.appear)
			tabTb ={getlocal("ac_tbdzz_tab1_v"..vo.appear),getlocal("ac_tbdzz_tab2_v"..vo.appear)}
			addIconStr = 'new_ac_tbdzz_icon_v3.png'
		end
    elseif key=='jtkcd' then
        acIconUrl = 'new_blueBg.png'
        addIconStr = 'new_ac_jtkcd_icon.png'
        openDialog=acJtkcdDialog:new()
		isNew = true
    elseif key=='flzb' then
        acIconUrl = 'new_blueBg.png'
        addIconStr = 'new_acFlzb_icon.png'
        openDialog=acFlzbDialog:new()
		isNew = true
        tabTb ={getlocal('ac_flzb_tab1'),getlocal('ac_flzb_tab2'),getlocal('ac_flzb_tab3'),getlocal('ac_flzb_tab4')}
    elseif key=='xwtb' then
        acIconUrl = 'new_blueBg.png'
        addIconStr = 'new_ac_xwtb_icon.png'
        openDialog=acXwtbDialog:new()
		isNew = true
        tabTb ={getlocal('ac_xwtb_tab1'),getlocal('ac_xwtb_tab2')}
		local vo = acXwtbVoApi:getAcVo()
		if vo.appear == 2 then
			addIconStr = 'acXwtb_icon_enter.png'
			acTitle = getlocal("activity_xwtb"..vo.appear.."_title")
			tabTb ={getlocal('ac_xwtb2_tab1'),getlocal('ac_xwtb2_tab2')}
		end 
    elseif key=='zzjx' then
        acIconUrl = 'new_blueBg.png'
        addIconStr = 'new_ac_zzjx_icon.png'
		local vo = acZzjxVoApi:getAcVo()
		if vo and vo.acCfg and vo.acCfg.version == 2 then --夏日至臻增加入口图标 [2021/06/09 by wangdongqi]
			addIconStr = 'new_ac_zzjx_icon_v1.png'
			acTitle = "activity_zzjx_title_v2"
		elseif vo and vo.version == 19 then
			addIconStr = 'ac_zzjx_icon_v19.png'
		end
		openDialog=acZzjxDialog:new()
		isNew = true
	elseif key=='bbw' then
		acIconUrl = 'new_blueBg.png'
        addIconStr = 'ac_bbw_icon_enter.png'
		acTitle = "ac_bbw_title"
		local vo = acBbwVoApi:getAcVo()
		if vo and vo.acCfg and vo.acCfg.showType==2 then
			acTitle = "ac_bbw"..vo.version.."_title"
			tabTb ={getlocal('ac_bbw_tab1'),getlocal('ac_bbw_tab2')}
			openDialog=acBbwCommonDialog:new()
		isNew = true
		end
	elseif key=='mjcs' then
        acIconUrl = 'new_blueBg.png'
        addIconStr = 'new_ac_mjcs_icon.png'
		openDialog=acMjcsDialog:new()
		isNew = true
		tabTb={getlocal("activity_mjcs_tab1"),getlocal("activity_mjcs_tab2")}
		local vo=acMjcsVoApi:getAcVo()
		local tab1_key = "activity_mjcs_tab1"
		local tab2_key = "activity_mjcs_tab2"
		if vo and vo.version and vo.version > 1 then
			addIconStr = "new_ac_mjcs_icon_v"..vo.version..".png"
			acTitle=getlocal("activity_mjcs_title_v"..vo.version)
			tab1_key = "activity_mjcs_tab1_v"..vo.version
			if vo.version >= 8 then
				acTitle=getlocal("activity_mjcs_title_v7")
				tab1_key = "activity_mjcs_tab1_v7"
			end
		end

		-- 第二个页签相关的
		if vo and vo.tab2Version and vo.tab2Version > 1 then
			tab2_key = "activity_mjcs_tab2_v"..vo.tab2Version
		end
		tabTb={getlocal(tab1_key),getlocal(tab2_key)}
	elseif key=='znjy' then
		local vo=acZnjyVoApi:getAcVo()
        acIconUrl = 'new_blueBg.png'
		addIconStr = 'new_ac_znjy_icon.png'
		if vo and vo.appear == 2 then
			addIconStr = 'new_ac_znjy2_icon.png'
		elseif vo and vo.appear == 3 then
			addIconStr = 'new_ac_znjy3_icon.png'
		elseif vo and vo.appear == 4 then
			addIconStr = 'new_ac_znjy4_icon.png'
		elseif vo and vo.appear == 5 then
			addIconStr = 'new_ac_znjy5_icon.png'
		elseif vo and vo.appear == 6 then
			addIconStr = 'new_ac_znjy6_icon.png'
		end
        openDialog=acZnjyDialog:new()
		isNew = true
		tabTb ={getlocal('ac_znjy_tab1'),getlocal('ac_znjy_tab2')}
	elseif key=='wrtg' then
        acIconUrl = 'new_blueBg.png'
        addIconStr = 'new_ac_wrtg_icon.png'
        openDialog=acWrtgDialog:new()
		isNew = true
		tabTb ={getlocal('ac_wrtg_tab1'),getlocal('ac_wrtg_tab2')}
		local vo=acWrtgVoApi:getAcVo()
		if vo and vo.version == 2 then
			addIconStr = 'ac_wrtg_icon_v2.png'
		elseif vo and vo.version == 3 then
			addIconStr = 'ac_wrtg_icon_v3.png'
		end
	elseif key=="lshg" then
		acIconUrl = 'new_blueBg.png'
		addIconStr = 'new_ac_lshg_icon.png'
		acTitle=getlocal("ac_lshg_title")
        openDialog=acLshgDialog:new()
		isNew = true
	elseif key=='bsjzzz' then
        acIconUrl = 'new_blueBg.png'
        addIconStr = 'new_ac_bsjzzz_icon.png'
        openDialog=acBsjzzzDialog:new()
		isNew = true
    elseif key=='gxhy' then
        acIconUrl = 'new_blueBg.png'
        addIconStr = 'new_ac_gxhy_icon.png'
        openDialog=acGxhyDialog:new()
		isNew = true
    elseif key=='jscs' then
        acIconUrl = 'new_blueBg.png'
        addIconStr = 'new_ac_jscs_icon.png'
        openDialog=acJscsDialog:new()
		isNew = true
        tabTb ={getlocal('ac_jscs_tab1'),getlocal('ac_jscs_tab2')}
	elseif key=='jscs2' then
        acIconUrl = 'new_blueBg.png'
        addIconStr = 'acJscs2_icon_entry.png'
        openDialog=acJscs2Dialog:new()
		isNew = true
        tabTb ={getlocal('ac_jscs2_tab1'),getlocal('ac_jscs2_tab2')}
    elseif key=='bjwz' then
        acIconUrl = 'new_blueBg.png'
        addIconStr = 'new_ac_bjwz_reward21.png'
		local vo=acBjwzVoApi:getAcVo()
		if vo and vo.version == 5 then
			addIconStr = 'ac_bjwz_enterIcon5.png'
		end
        openDialog=acBjwzDialog:new()
		isNew = true
        tabTb ={getlocal('ac_bjwz_tab1'),getlocal('ac_bjwz_tab2')}
	elseif key=='nsx' then
		local vo=acNsxVoApi:getAcVo()
        acIconUrl = 'new_blueBg.png'
        addIconStr = 'new_acNsx_icon_entry.png'
        openDialog=acNsxDialog:new()
        isNew = true
        tabTb ={getlocal('ac_nsx_tab1'),getlocal('ac_nsx_tab2'),getlocal('ac_nsx_tab3')}
		if vo and vo.appear == 2 then
			addIconStr = 'new_acNsx_c'..vo.appear..'_icon_entry.png'
			acTitle = getlocal('activity_nsx_c'..vo.appear..'_title')
			tabTb ={getlocal('ac_nsx_c'..vo.appear..'_tab1'),getlocal('ac_nsx_c'..vo.appear..'_tab2'),getlocal('ac_nsx_c'..vo.appear..'_tab3')}
		end
	elseif key=='rcxl1' then
        acIconUrl = 'new_blueBg.png'
        addIconStr = 'new_acRcxl1_icon_entry.png'
        openDialog=acRcxl1Dialog:new()
        isNew = true
	elseif key=='rcxl2' then
        acIconUrl = 'new_blueBg.png'
        addIconStr = 'new_acRcxl2_icon_entry.png'
        openDialog=acRcxl2Dialog:new()
		isNew = true
	elseif key=='rjdj' then
        acIconUrl = 'blueBg.png'
        addIconStr = 'ac_rjdj_eIcon.png'
		local vo=acRjdjVoApi:getAcVo()
		if vo and vo.appear == 2 then
			addIconStr = "ac_rjdj_eIcon"..vo.appear..".png"
			acTitle = getlocal("activity_rjdj_title_v"..vo.appear)

		end

        openDialog=acRjdjDialog:new()
		isNew = true
	elseif key=='zsbbx' then
        acIconUrl = 'blueBg.png'
        addIconStr = 'ac_zsbbx_v1_eIcon.png'
		local vo = acZsbbxVoApi:getAcVo()
        openDialog=acZsbbxDialog:new()
		isNew = true
		tabTb ={getlocal('ac_zsbbx_tab1'),getlocal('ac_zsbbx_tab2')}
		if vo and vo.version == 2 then
			acTitle = getlocal("activity_zsbbx_title_v2")
			tabTb = {getlocal('ac_zsbbx_tab1_v2'),getlocal('ac_zsbbx_tab2_v2')}
		end
	elseif key=='mrdlzx' then
		acTitle=getlocal("activity_mrdlzx_title")
        acIconUrl = 'blueBg.png'
        addIconStr = 'ac_mrdlzx_icon.png'
        openDialog=acMrdlzxDialog:new()
		isNew = true
	elseif key == 'zsfd' then -- 赠送福袋  [2021/06/15 by wangdongqi]
		acIconUrl = 'blueBg.png'
		addIconStr = 'new_acZsfd_icon.png'
		local vo= acZsfdVoApi:getAcVo()
		if vo.version > 1 then 
			addIconStr = 'new_acZsfd_icon_'..vo.version..'.png'
			if vo and vo.version == 2 then
				acTitle = getlocal("activity_zsfd_title_v2")
			elseif vo and vo.version == 3 then
				acTitle = getlocal("activity_zsfd_title_v3")
			elseif vo and vo.version == 4 then
				acTitle = getlocal("activity_zsfd_title_v4")
				addIconStr = 'new_acZsfd_icon_4.png'
			elseif vo and vo.version == 5 then
				addIconStr = 'new_acZsfd_icon.png'
			end
		end
		openDialog = acZsfdDialog:new()
		isNew = true
	elseif key=='yxrq' then
        acIconUrl = 'blueBg.png'
        addIconStr = 'ac_yxrq_icon.png'
        openDialog=acYxrqDialog:new()
		isNew = true
	elseif key=='fglp' then
        acIconUrl = 'blueBg.png'
        addIconStr = 'ac_fglp_icon.png'
        openDialog = acFglpDialog:new()
		isNew = true
	elseif key=='rcxl3' then
        acIconUrl = 'new_blueBg.png'
        addIconStr = 'ac_rcxl3_enter_icon.png'
        openDialog=acRcxl3Dialog:new()
		isNew = true
		tabTb ={getlocal('ac_rcxl3_tab1'),getlocal('ac_rcxl3_tab2')}
	elseif key=='pjlx' then
        acIconUrl = 'new_blueBg.png'
        addIconStr = 'ac_pjlx_icon.png'
		local vo= acPjlxVoApi:getAcVo()
		if vo.version >= 2 then 
			addIconStr = "ac_pjlx_icon_v"..vo.version..".png"
		end
        openDialog=acPjlxDialog:new()
		isNew = true
        tabTb ={getlocal('ac_pjlx_tab1'),getlocal('ac_pjlx_tab2'),getlocal('ac_pjlx_tab3')}

		if vo and vo.version >= 5 then
			acTitle = getlocal("activity_pjlx_title_v"..vo.version)
			tabTb = {getlocal("ac_pjlx_tab1_v"..vo.version),getlocal("ac_pjlx_tab2_v"..vo.version),getlocal("ac_pjlx_tab3_v"..vo.version)}
		end
		if vo and vo.version == 6 then
			addIconStr = "ac_pjlx_icon_v5.png"
			acTitle = getlocal("activity_pjlx_title_v5")
			tabTb = {getlocal("ac_pjlx_tab1_v5"),getlocal("ac_pjlx_tab2_v5"),getlocal("ac_pjlx_tab3_v5")}
		end
	elseif key=='yjxd' then -- 营救行动 add by wangdongqi [2021/08/31]
        acIconUrl = 'blueBg.png'
        addIconStr = 'ac_fglp_icon.png'
        openDialog = acYjxdDialog:new()
		isNew = true
	elseif key=='jzgf' then
        acIconUrl = 'new_blueBg.png'
        addIconStr = 'ac_jzgf_icon.png'
        openDialog=acJzgfDialog:new()
		isNew = true
        tabTb ={getlocal('ac_jzgf_tab1'),getlocal('ac_jzgf_tab2'),getlocal('ac_jzgf_tab3')}
	elseif key=='gxzj' then
        acIconUrl = 'blueBg.png'
        addIconStr = 'ac_gxzj_enter_icon.png'
        openDialog = acGxzjDialog:new()
		isNew = true
	elseif key=='yfqh' then
        -- acIconUrl = 'blueBg.png'
        addIconStr = 'ac_yfqh_enter_icon.png'
		tabTb ={getlocal('ac_yfqh_tab1'),getlocal('ac_yfqh_tab2')}
		local vo= acYfqhVoApi:getAcVo()
		if vo.appear > 1 then
			addIconStr = "ac_yfqh_icon_v" .. vo.appear .. ".png"
			acTitle = getlocal("activity_yfqh_title_v" .. vo.appear)
			tabTb ={getlocal('ac_yfqh_tab1_v2'),getlocal('ac_yfqh_tab2_v2')}
		end
        openDialog = acYfqhDialog:new()
		isNew = true
	elseif key=='tthq' then
		acTitle=getlocal("ac_tthq2_title")
        acIconUrl = 'blueBg.png'
        addIconStr = 'ac_tthq_icon.png'
		local vo= acTthqVoApi:getAcVo()
		if vo.appear == 4 or vo.appear == 5 or vo.appear == 6 or vo.appear == 7 then
			openDialog = acTthqDialog_Thanksgiving:new()
			if vo.appear == 5 then	
				addIconStr = 'ac_tthq_icon_v5.png'	
			elseif vo.appear == 6 then	
				addIconStr = 'ac_tthq_icon_v6.png'
			elseif vo.appear == 7 then
				addIconStr = 'ac_tthq_icon_v7.png'
			end
		else
			openDialog = acTthqDialog:new()
		end
		isNew = true
	elseif key=='zshp' then
        acIconUrl = 'blueBg.png'
        addIconStr = 'ac_zshp_icon.png'
        openDialog = acZshpDialog:new()
		isNew = true
	elseif key=='flzk' then
        -- acIconUrl = 'blueBg.png'
        addIconStr = 'ac_flzk_enter_icon.png'
        openDialog = acFlzkDialog:new()
		isNew = true
		tabTb ={getlocal('ac_flzk_tab1'),getlocal('ac_flzk_tab2')}
	elseif key=='dlft' then -- 点亮飞艇
		acIconUrl = 'blueBg.png'
        addIconStr = 'ac_dlft_icon.png'
        if (acDlftVoApi:getAcVo().appear or 1)>1 then
        	addIconStr="ac_dlft_icon"..acDlftVoApi:getAcVo().appear..".png"
        end
        openDialog = acDlftDialog:new()
		isNew = true
		tabTb ={getlocal('ac_dlft_tab1'),getlocal('ac_dlft_tab2')}
	elseif key == "foolday2022" then -- 愚人节活动
		acIconUrl = 'blueBg.png'
        addIconStr = 'ac_yrj2022_icon.png'
        openDialog = acYrjDialog:new()
		isNew = true
		local vo = activityVoApi:getActivityVo("foolday2022")
		if vo and vo.appear > 1 then
			local verStr = "_v"..vo.appear
			addIconStr = "ac_yrj2022_icon"..verStr..".png"
			acTitle = getlocal("activity_foolday2022_title"..verStr)
		end
	elseif key == 'fhjtb' then -- 复活节探宝
		acIconUrl = 'blueBg.png'
        addIconStr = 'ac_fhjtb_icon.png'
        openDialog = acFhjtbDialog:new()
		isNew = true
		tabTb ={getlocal('ac_fhjtb_tab1'),getlocal('ac_fhjtb_tab2')}
	elseif key == "ftlb" then --飞艇礼包
		acTitle = acFtlbVoApi:getTitleKey()
		acIconUrl = 'blueBg.png'
		addIconStr = "ac_ftlb_icon.png"
		if acFtlbVoApi and acFtlbVoApi:getVersionId() and acFtlbVoApi:getVersionId() > 1 then
        	addIconStr = "ac_ftlb_icon_v"..acFtlbVoApi:getVersionId()..".png"
        end
		openDialog = acFtlbDialog:new()
		isNew = true
	elseif key == "allianceDinner" then
		acIconUrl = 'blueBg.png'
        addIconStr = 'ac_aDinner_icon.png'
        openDialog = acAllianceDinnerDialog:new()
		isNew = true
		tabTb = {getlocal('ac_allianceDinner_tab1'),getlocal('ac_allianceDinner_tab2'),getlocal('ac_allianceDinner_tab3')}
    --##autoCoder##
	elseif key=='zlcb' then --战略储备
		acIconUrl = 'blueBg.png'
		addIconStr = 'ac_zlcb_icon.png'
		openDialog = acZlcbDialog:new()
		isNew = true
	elseif key=='fqzz' then --奋起直追
		acIconUrl = 'blueBg.png'
		local vo = acFqzzVoApi:getAcVo()
		local cfg = vo.acCfg
		if cfg.version == 1 then
			addIconStr = 'ac_fqzz_icon_'..acFqzzVoApi:getCenterShipType()..'.png'
		elseif cfg.version == 2 then
			addIconStr = 'ac_fqzz_icon_v2.png'
		elseif cfg.version == 3 then
			addIconStr = 'ac_fqzz_icon_v3.png'
		end
		tabTb ={getlocal('ac_fqzz_tab1'),getlocal('ac_fqzz_tab2')}
		openDialog = acFqzzDialog:new()
		isNew = true
	elseif key=="lzjs" then
		acIconUrl = 'blueBg.png'
		-- addIconStr = 'ac_lzjs_icon.png'
		addIconStr = 'ac_2022FH_hby.png'
		addIconScale = 0.5
		tabTb = {getlocal("ac_lzjs_tab1")}
		openDialog = acLzjsMainDialog:new()
		isNew = true
		local vo= acLzjsVoApi:getAcVo()
		if vo and vo.appear > 1 then 
			acTitle = getlocal("activity_lzjsv"..vo.appear.."_title")
			if vo.appear == 3 then
				tabTb = {getlocal("ac_lzjs_tab1"),getlocal("ac_lzjs_tab2")}
				addIconScale = 1
				addIconStr = 'ac_lzjs_icon_v3.png'
			end
		end
	elseif key=='cszx' then --擦拭阵型
		acIconUrl = 'blueBg.png'
		addIconStr = 'ac_cszx_icon.png'
		tabTb ={getlocal('ac_cszx_tab1'),getlocal('ac_cszx_tab2')}
		openDialog = acCszxDialog:new()
		isNew = true
	elseif key=='qmqg' then --全民抢购
		acIconUrl = 'blueBg.png'
		addIconStr = 'ac_qmqg_icon.png'
		local vo = acQmqgVoApi:getAcVo()
		if vo and vo.acCfg.version == 2 then
			addIconStr = 'ac_qmqg_icon_v2.png'
			acTitle = getlocal("activity_qmqg_v2_title")
		end
		if vo and vo.acCfg.version == 3 then
			addIconStr = 'ac_qmqg_icon_v3.png'
		end
		tabTb ={getlocal('ac_qmqg_tab1'),getlocal('ac_qmqg_tab2')}
		openDialog = acQmqgDialog:new()
		isNew = true
	elseif key=="pjjl" then
		openDialog=acPjjlDialog
		acIconUrl = "ac_pjjl_icon.png"
		tabTb ={getlocal("ac_pjjl_tab1"),getlocal("ac_pjjl_tab2")}
	elseif key=="nzcx" then -- 年中促销
		acIconUrl = 'blueBg.png'
		addIconStr = 'ac_nzcx_icon.png'
		tabTb ={getlocal('ac_nzcx_tab1'),getlocal('ac_nzcx_tab2')}
		openDialog = acNzcxDialog:new()
		isNew = true
	elseif key=='jlxy' then --将领学院
		acIconUrl = 'blueBg.png'
		addIconStr = 'ac_jlxy_icon.png'
		tabTb ={getlocal('ac_jlxy_tab1'),getlocal('ac_jlxy_tab2')}
		openDialog = acJlxyDialog:new()
		isNew = true
	elseif key=="planegame" then
		openDialog=acPlaneGameDialog:new()
		isNew = true
		acIconUrl = "acPlaneGameIcon.png"
	elseif key=="qyhd" then -- 祈愿活动
		acIconUrl = 'blueBg.png'
		addIconStr = 'ac_qyhd_icon.png'
		openDialog = acQyhdDialog:new()
		isNew = true
	elseif key=='sykt' then --石油勘探
		acIconUrl = 'blueBg.png'
		addIconStr = 'ac_sykt_icon.png'
		openDialog = acSyktDialog:new()
		isNew = true
	elseif key=="qcbs" then -- 祈愿活动
		acIconUrl = 'blueBg.png'
		addIconStr = 'ac_qcbs_icon.png'
		openDialog = acQcbsDialog:new()
		isNew = true
		local vo=acQcbsVoApi:getAcVo()
		if vo and vo.appear then
			if vo.appear == 2 then
				acTitle = getlocal("activity_qcbs_title_v" .. vo.appear)
				addIconStr = "ac_qcbs_v2_icon.png"
			end
		end

	elseif key=='xytz' then --幸运骰子
		acIconUrl = 'blueBg.png'
		addIconStr = 'ac_xytz_icon.png'
		openDialog = acXytzDialog:new()
		isNew = true
	elseif key=="jzpy" then -- 极致培养
		acIconUrl = 'blueBg.png'
		addIconStr = acJzpyVoApi:getAcIcon()
		openDialog = acJzpyDialog:new()
		isNew = true
	elseif key=="bsky" then -- 博士科研
		acIconUrl = 'blueBg.png'
		addIconStr = 'ac_bsky_icon.png'
		openDialog = acBskyDialog:new()
		isNew = true
	elseif key=="kjjh" then -- 补给科技进化
		acIconUrl = 'blueBg.png'
		addIconStr = 'ac_kjjh_icon.png'
		tabTb ={getlocal("ac_kjjh_tab1"), getlocal("ac_kjjh_tab2"), getlocal("ac_kjjh_tab3")}
		openDialog = acBjkjjhDialog:new()
		isNew = true
	elseif key=="dbzb" then -- 争夺宝藏
		acIconUrl = 'blueBg.png'
		addIconStr = 'ac_dbzb_icon.png'
		tabTb ={getlocal("activity_dbzb_tab1"), getlocal("activity_dbzb_tab2"), getlocal("activity_dbzb_tab3")}
		openDialog = acDbzbDialog:new()
		isNew = true
	elseif key=="hhjs" then -- 合成争霸
		acIconUrl = 'blueBg.png'
		addIconStr = 'ac_bsky_icon.png'
		openDialog = acHhjsDialog:new()
		isNew = true
	elseif key == "zzft" then -- 组装飞艇
		acIconUrl = 'blueBg.png'
		addIconStr = 'ac_zzft_icon.png'
		tabTb ={getlocal("ac_zzft_tab1"), getlocal("ac_zzft_tab2"), getlocal("ac_zzft_tab3")}
		openDialog = acZzftDialog:new()
		isNew = true
	elseif key=='rjdj2' then -- 日进斗金2
        acIconUrl = 'blueBg.png'
        addIconStr = 'ac_rjdj2_icon.png'
        openDialog=acRjdj2Dialog:new()
		isNew = true
		local vo = acRjdj2VoApi:getAcVo()
		if vo and (vo.version == 2 or vo.version == 3) then
			acTitle = "activity_rjdj2_title_v2"
		end
	elseif key == "hstqd" then
        acIconUrl = 'blueBg.png'
        addIconStr = 'ac_hstqd_enterIcon1.png'
        openDialog=acHstqdDialog:new()
		isNew = true
	elseif key == "yhzc" then -- 远海侦查
		acIconUrl = 'blueBg.png'
        addIconStr = 'ac_yhzc_enterIcon.png'
        openDialog=acYhzcDialog:new()
		isNew = true
	elseif key=='jjsjs' then
        acIconUrl = 'blueBg.png'
        addIconStr = 'ac_jjsjs_icon.png'
        openDialog=acJjsjsDialog:new()
		isNew = true
	elseif key=='sjhx2' then
        acIconUrl = 'blueBg.png'
        addIconStr = 'new_ac_sjhx_enterIcon.png'
		tabTb = {getlocal("ac_sjhx2_tab1"),getlocal("ac_sjhx2_tab2")}
        openDialog=acSjhx2Dialog:new()
		isNew = true
	elseif key == "zbbk" then -- 装扮宝库
        acIconUrl = 'blueBg.png'
        addIconStr = 'ac_zbbk_enterIcon.png'
		tabTb ={getlocal("ac_zbbk_tab1"), getlocal("ac_zbbk_tab2")}

		local vo = acZbbkVoApi:getAcVo()
		if vo and vo.appear and vo.appear >= 2 then
			addIconStr = 'ac_zbbk_enterIcon_v'..vo.appear..'.png'
		end

        openDialog=acZbbkDialog:new()
		isNew = true
	elseif key=="jynd" then
		acIconUrl = 'blueBg.png'
        addIconStr = 'ac_jynd_enterIcon.png'
        openDialog=acJyndDialog:new()
		isNew = true
	elseif key == "xnlh" then -- 新年礼盒
        acIconUrl = 'blueBg.png'
        addIconStr = 'ac_xnlh_icon.png'
        openDialog=acXnlhDialog:new()
		isNew = true
	elseif key == "elslpd" then -- 俄罗斯轮盘赌
        acIconUrl = 'blueBg.png'
        addIconStr = 'ac_elslpd_icon.png'
		local vo = acElslpdVoApi:getAcVo()
		print("================================")
		print(vo.acCfg.version)
		if vo and vo.acCfg and vo.acCfg.version >= 2 then
			addIconStr = 'ac_elslpd_icon_v'..vo.acCfg.version..'.png'
		end
        openDialog=acElslpdDialog:new()
		isNew = true
	elseif key=="zbjlds" then
		openDialog=acZbjldsDialog:new()
		isNew = true
		acIconUrl = "ac_zbjlds_icon.png"
		tabTb ={getlocal("ac_zbjlds_tab1"),getlocal("ac_zbjlds_tab2")}
	elseif key=="xygj" then -- 携友共进
		acIconUrl = 'blueBg.png'
		addIconStr = 'ac_xygj_icon.png'
		-- openDialog = acXyjlDialog:new()携友共进的首页逻辑特殊处理，用acXygjVoApi:showMainDialog()来处理显示
    elseif key == "tycj" then -- 汤圆抽奖
        acIconUrl = 'blueBg.png'
        addIconStr = 'ac_tycj_icon.png'
		tabTb ={getlocal("acTycj_tab1"), getlocal("acTycj_tab2"), getlocal("acTycj_tab3")}
		local vo = acTycjVoApi:getAcVo()
		if vo and vo.appear and vo.appear >= 2 then
			acTitle = getlocal("activity_tycjV"..vo.appear.."_title")
			addIconStr = "ac_tycj_icon_v"..vo.appear..".png"
			tabTb ={getlocal("acTycj_v2_tab1"), getlocal("acTycj_v2_tab2"), getlocal("acTycj_v2_tab3")}
		end
        openDialog=acTycjDialog:new()
		isNew = true
    elseif key == "szrh" then -- 数字融合
        acIconUrl = 'blueBg.png'
        addIconStr = 'ac_szrh_icon.png'
        tabTb ={getlocal("ac_szrh_tab1"),getlocal("ac_szrh_tab2")}
        openDialog=acSzrhDialog:new()
		isNew = true
    elseif key == "jtzdy" then -- 军团总动员
        acIconUrl = 'blueBg.png'
        addIconStr = 'ac_jtzdy_icon.png'
        tabTb ={getlocal("ac_jtzdy_tab1"), getlocal("ac_jtzdy_tab2"), getlocal("ac_jtzdy_tab3"), getlocal("ac_jtzdy_tab4")}
        openDialog=acJtzdyDialog:new()
		isNew = true
    elseif key == "shcj" then -- 深海采集
        acIconUrl = 'blueBg.png'
        addIconStr = 'ac_shcj_icon.png'
        tabTb ={getlocal("ac_shcj_tab1"),getlocal("ac_shcj_tab2")}
        openDialog=acShcjDialog:new()
		isNew = true
	elseif key == "xycg" then -- 幸运采购
		addIconStr = 'ac_xycg_enter_icon.png'
        openDialog = acXycgDialog:new()
		isNew = true
		tabTb ={getlocal('ac_xycg_tab1'),getlocal('ac_xycg_tab2')}
	elseif key == "xzzz" then -- 旋转指针
		addIconStr = 'ac_xzzz_enter_icon.png'
        openDialog = acXzzzDialog:new()
		isNew = true
	elseif key=="hllx" then -- 好礼连线
		acIconUrl = 'blueBg.png'
		addIconStr = 'ac_hllx_icon.png' 
		acTitle = getlocal('ac_hllx_title')
		openDialog = acGoodGiftLigatureDialog:new()
		isNew = true
	elseif key=="zjbp" then -- 传记比拼
		acIconUrl = 'blueBg.png'
		addIconStr = 'ac_zjbp_icon.png'
		acTitle = getlocal('ac_zjbp_title')
		tabTb ={ getlocal('ac_zjbp_tab1_title'),getlocal('ac_zjbp_tab2_title')}
		openDialog = acZjbpDialog:new()
		isNew = true
	elseif key == "jjjg" then -- 集结进攻
	elseif key=="ftyx" then -- 飞艇演习
		acIconUrl = 'blueBg.png'
		addIconStr = 'ac_ftyx_icon.png'
		local vo = acFtyxVoApi:getAcVo()
		if vo and vo.appear and vo.appear >= 2 then
			addIconStr = 'ac_ftyx_icon_v'..vo.appear..'.png'
		end

		acTitle = getlocal('ac_ftyx_title')
		local vo=acFtyxVoApi:getAcVo()
		tabTb ={getlocal('ac_ftyx_tab1'),getlocal('ac_ftyx_tab3'),getlocal('ac_ftyx_tab2'),getlocal('ac_ftyx_tab4')}
		if vo.acCfg.funcOpen == 0 then
			table.remove(tabTb,3)
		end
		openDialog = acFtyxDialog:new()
		isNew = true
	elseif key=="ljmx" then 
		acIconUrl = 'blueBg.png'
		addIconStr = 'ac_ljmx_icon.png'
		acTitle = getlocal('ac_ljmx_title')
		openDialog = acLjmxDialog:new()
		isNew = true
	elseif key=="jsct" then -- 传记比拼
		acIconUrl = 'blueBg.png'
		addIconStr = 'ac_Jsct_icon.png'
		acTitle = getlocal('ac_jsct_title')
		tabTb ={ getlocal('ac_jsct_tab1_title'),getlocal('ac_jsct_tab2_title')}
		openDialog = acJsctDialog:new()
		isNew = true
	elseif key=="jhzz" then -- 军火转赠  --如果你要换这个皮 好兄弟  听我的 直接重写
		acIconUrl = 'blueBg.png'
		addIconStr = 'ac_jhzz_icon.png'
		addIconScale = 1
		acTitle = getlocal('ac_jhzz_title')
		tabTb ={getlocal("activity_Jhzz_tab1"),getlocal("activity_Jhzz_tab2"),getlocal("activity_Jhzz_tab3")}
		openDialog = acJhzzDialog:new()
		isNew = true
	elseif key=="yjqx" then -- 传记比拼
		acIconUrl = 'blueBg.png'
		addIconStr = 'ac_yjqx_icon.png'
		acTitle = getlocal("ac_yjqx_title")
		tabTb ={ getlocal('ac_yjqx_tab1'),getlocal('ac_yjqx_tab2'),getlocal('ac_yjqx_tab3')}
		local vo = acYjqxVoApi:getAcVo()
		if vo and vo.appear and vo.appear >= 3 then
			addIconStr = 'ac_yjqx_icon_v'..vo.appear..'.png'
			acTitle = getlocal("ac_yjqx_title_v"..vo.appear)
			tabTb ={ getlocal('ac_yjqx_tab1_v'..vo.appear),getlocal('ac_yjqx_tab2_v'..vo.appear),getlocal('ac_yjqx_tab3_v'..vo.appear)}
		end
		openDialog = acYjqxDialog:new()
		isNew = true
	elseif key=="jjry" then 
		acIconUrl = 'blueBg.png'
		addIconStr = 'ac_jjry_icon.png'
		local vo = acJjryVoApi:getAcVo()
		if vo and vo.appear and vo.appear >= 2 then
			addIconStr = 'ac_jjry_icon_v'..vo.appear..'.png'
		end
		acTitle = getlocal("ac_jjry_jjyx_title")
		openDialog = acJjryDialog:new()
		isNew = true
	elseif key=='xwlk' then
        addIconStr = "new_acXwlk_icon.png"
        openDialog = acXwlkDialog
        acTitle = getlocal("acXwlk_title")
		tabTb = {getlocal("acXwlk_tab1"),getlocal("acXwlk_tab2"),getlocal("acXwlk_tab3"),getlocal("acXwlk_tab4")}
	elseif key=='fsjnl' then
        addIconStr = "new_acFsjnl_icon.png"
        openDialog = acFsjnlDialog
        acTitle = getlocal("acFsjnl_title")
		tabTb = {getlocal("acFsjnl_tab1"),getlocal("acFsjnl_tab2"),getlocal("acFsjnl_tab3")}
	elseif key=='jhsz' then
        addIconStr = "new_ac_jhsz_icon.png"
        openDialog = acJhszDialog
        acTitle = getlocal("acJhsz_title")
		tabTb = {getlocal("acJhsz_tab1"),getlocal("acJhsz_tab2"),getlocal("acJhsz_tab3")}
	elseif key=="lpbx" then 
		local vo = acLpbxVoApi:getAcVo()
		acIconUrl = 'blueBg.png'
		if vo and vo.appear then
			acTitle = getlocal('ac_lpbx_title_v' .. vo.appear)
			addIconStr = 'ac_lpbx_icon_v' .. vo.appear .. ".png"
		end
		openDialog = acLpbxDialog:new()
		isNew = true
	elseif otherAcKey[key] then
		local verStr = ""
		local vo,voApi,requireTb,acDialog=activityVoApi2:getAcData(key)
		if vo and vo.appear and vo.appear > 1 then
			verStr = "_v"..vo.appear
		end
        addIconStr = "acIcon_"..key..verStr.."_icon.png"
		acTitle = "activity_"..key.."_title"..verStr
		if acDialog then
			openDialog = acDialog
		end
		local tabNum = otherAcKey[key]
		if tabNum > 1 then
			tabTb = {}
			for i = 1, tabNum, 1 do
				table.insert(tabTb, getlocal("ac_"..key.."_tab"..i..verStr))
			end
		end
	elseif key=="ylc" then
        addIconStr = "ac_ylc_icon.png"
        openDialog = acYlcDialog
		local vo = acYlcVoApi:getAcVo()
        acTitle = vo and getlocal("acYlc_title_v"..vo.version) or getlocal("acYlc_title_v1")
		tabTb = {acTitle,getlocal("market")}
	elseif key=="qdzl" then
        addIconStr = "ac_qdzl_icon.png"
        openDialog = acQdzlDialog
		local vo = acQdzlVoApi:getAcVo()
        acTitle = vo and getlocal("acQdzl_title_v"..vo.version) or getlocal("acQdzl_title_v1")
	elseif key=="jyzdy" then 
		local vo = acJyzdyVoApi:getAcVo()
		acIconUrl = 'blueBg.png'
		acTitle =  getlocal('ac_jyzdy_title_v1')
		addIconStr = "ac_jyzdy_icon_v1.png"
		if vo and vo.appear then
			acTitle = getlocal('ac_jyzdy_title_v' .. vo.appear)
			addIconStr = 'ac_jyzdy_icon_v' .. vo.appear .. ".png"
		end
		openDialog = acJyzdyDialog:new()
		isNew = true
	elseif key=="zlbs" then
        addIconStr = "ac_zlbs_icon.png"
        openDialog = acZlbsDialog
		local vo = acZlbsVoApi:getAcVo()
        acTitle = vo and getlocal("acZlbs_title_v"..vo.version) or getlocal("acZlbs_title_v1")
		tabTb = {getlocal("acZlbs_tab1_v"..vo.version),getlocal("acZlbs_tab2_v"..vo.version)}
	elseif key=="ydcz" then 
		local vo = acYdczVoApi:getAcVo()
		acIconUrl = 'blueBg.png'
		acTitle =  getlocal('activity_ydcz_title')
		addIconStr = "ac_ydcz_icon.png"
		openDialog = acYdczDialog:new()
		isNew = true
	elseif key=="shwj" then 
		local vo = acShwjVoApi:getAcVo()
		acIconUrl = 'blueBg.png'
		acTitle =  getlocal('activity_shwj_title')
		addIconStr = "ac_shwj_icon.png"
		openDialog = acShwjDialog:new()
		isNew = true
		tabTb = {getlocal("ac_shwj_tab1"),getlocal("ac_shwj_tab2")}
	elseif key=="fshh" then 
		local vo = acFshhVoApi:getAcVo()
		acIconUrl = 'blueBg.png'
		acTitle =  getlocal('ac_fshh_title_v1')
		addIconStr = "ac_fshh_icon_v1.png"
		if vo and vo.textVer then
			acTitle = getlocal('ac_fshh_title_v' .. vo.textVer)
			addIconStr = 'ac_fshh_icon_v' .. vo.appear .. ".png"
		end
		tabTb = {getlocal("ac_fshh_tab1_v"..vo.textVer),getlocal("ac_fshh_tab2_v"..vo.textVer),getlocal("ac_fshh_tab3_v"..vo.textVer)}
		openDialog = acFshhDialog:new()
		isNew = true
	elseif key=="ddp" then 
		local vo = acDdpVoApi:getAcVo()
		acIconUrl = 'blueBg.png'
		acTitle =  getlocal('ac_ddp_title_v1')
		addIconStr = "ac_ddp_icon_v1.png"
		if vo and vo.appear then
			acTitle = getlocal('ac_ddp_title_v' .. vo.appear)
			addIconStr = 'ac_ddp_icon_v' .. vo.appear .. ".png"
		end
		tabTb = {getlocal("ac_ddp_tab1_v"..vo.appear),getlocal("ac_ddp_tab2_v"..vo.appear)}
		openDialog = acDdpDialog:new()
		isNew = true
	elseif key=="lhljBox" then 
		acIconUrl = 'blueBg.png'
		acTitle =  getlocal('activity_lhljBox_title')
		addIconStr = "ac_lhlj_icon.png"
		tabTb = {}
		openDialog = acLhljBoxMainDialog:new()
		isNew = true
	elseif key=="cwzj" then 
		local vo = acCwzjVoApi:getAcVo()
		acIconUrl = 'blueBg.png'
		acTitle =  getlocal('ac_cwzj_title')
		addIconStr = "ac_cwzj_icon.png"
		tabTb = {getlocal("ac_cwzj_tab1"),getlocal("ac_cwzj_tab2")}
		openDialog = acCwzjDialog:new()
		isNew = true
	elseif key=="jjsw" then 
		acTitle =  getlocal('ac_jjsw_title')
		addIconStr = "ac_jjsw_icon.png"
		tabTb = {getlocal("ac_jjsw_tab1"),getlocal("ac_jjsw_tab2"),getlocal("ac_jjsw_tab3")}
		openDialog = acJjswDialog:new()
		isNew = true
	elseif key=="jlby" then 
		local vo = acJlbyVoApi:getAcVo()
		acIconUrl = 'blueBg.png'
		acTitle =  getlocal('ac_jlby_title')
		addIconStr = "ac_jlby_icon.png"
		tabTb = {getlocal("ac_jlby_tab1"),getlocal("ac_jlby_tab2")}
		openDialog = acJlbyDialog:new()
		isNew = true
	elseif key=="hwsr" then 
		local vo = acHwsrVoApi:getAcVo()
		acIconUrl = 'blueBg.png'
		acTitle =  getlocal('ac_hwsr_title')
		addIconStr = "ac_hwsr_icon.png"
		tabTb = {getlocal("ac_hwsr_tab1"),getlocal("ac_hwsr_tab2")}
		openDialog = acHwsrDialog:new()
		isNew = true
	elseif key=="sjgl" then 
		local vo = acSjglVoApi:getAcVo()
		acIconUrl = 'blueBg.png'
		acTitle =  getlocal('ac_sjgl_title')
		addIconStr = "ac_sjgl_icon.png"
		tabTb = {getlocal("ac_sjgl_tab1"),getlocal("ac_sjgl_tab2")}
		openDialog = acSjglDialog:new()
		isNew = true
	elseif key=='fdqgz' then
        addIconStr = "acFdqgz_icon.png"
        openDialog = acFdqgzDialog
        acTitle = getlocal("acFdqgz_title")
		tabTb = {getlocal("acFdqgz_tab1"),getlocal("acFdqgz_tab2"),getlocal("acFdqgz_tab3")}
	elseif key=="xpggl" then
        addIconStr = "ac_xpggl_icon.png"
        openDialog = acXpgglDialog
		local vo = acXpgglVoApi:getAcVo()
        acTitle = vo and getlocal("acXpggl_title_v"..vo.version) or getlocal("acXpggl_title_v1")
    elseif key=="xpyfs" then 
		local vo = acXpyfsVoApi:getAcVo()
		acIconUrl = 'blueBg.png'
		acTitle =  getlocal('ac_xpyfs_title')
		addIconStr = "ac_xpyfs_icon.png"
		tabTb = {getlocal("ac_xpyfs_tab1"),getlocal("ac_xpyfs_tab2")}
		openDialog = acXpyfsDialog:new()
		isNew = true
	elseif key=="double12" then 
		acIconUrl = 'blueBg.png'
		acTitle =  getlocal('activity_double12_title')
		addIconStr = "acIcon_double12_icon.png"
		openDialog = acDouble12Dialog:new()
		isNew = true
    elseif key=="yxrhl" then 
		local vo = acYxrhlVoApi:getAcVo()
		acIconUrl = 'acYhrhl_icon.png'
		acTitle =  getlocal('ac_yxrhl_title')
		openDialog = acYxrhlDialog:new()
		isNew = true
	elseif key=="lmzj" then 
		acIconUrl = 'blueBg.png'
		acTitle =  getlocal('activity_lmzj_title')
		addIconStr = "blueBg.png"
		openDialog = acLmzjDialog:new()
		isNew = true
    elseif key=="qbqq" then 
        local vo = acQbqqVoApi:getAcVo()
		acIconUrl = 'blueBg.png'
		acTitle =  getlocal('ac_qbqq_title_v' .. vo.appear)
		addIconStr = "ac_qbqq_icon_v" .. vo.appear .. ".png"
		tabTb = {getlocal("ac_qbqq_tab1_v" .. vo.appear),getlocal("ac_qbqq_tab2_v" .. vo.appear),getlocal("ac_qbqq_tab3_v" .. vo.appear)}
		openDialog = acQbqqDialog:new()
		isNew = true
    elseif key=="dlsjl" then 
        local vo = acDlsjlVoApi:getAcVo()
		acIconUrl = 'blueBg.png'
		acTitle =  getlocal('ac_dlsjl_title_v' .. vo.appear)
		addIconStr = "ac_dlsjl_icon.png"
		tabTb = {}
		openDialog = acDlsjlDialog:new()
		isNew = true
	elseif key=="kbhs" then
		acIconUrl = "blueBg.png"
		acTitle =  getlocal("activity_kbhs_title")
		addIconStr = "acIcon_xyc_icon.png"
	elseif key=="lbdb" then 
        local vo = acLbdbVoApi:getAcVo()
		acTitle =  getlocal("ac_lbdb_title")
		addIconStr = "ac_lbdb_icon.png"
		tabTb = {getlocal("ac_lbdb_tab1"),getlocal("ac_lbdb_tab2"),getlocal("ac_lbdb_tab3")}
		openDialog = acLbdbDialog:new()
		isNew = true
	elseif key=="mmpy" then
		local vo = acMmpyVoApi:getAcVo()
		acIconUrl = "ac_mmpy_icon_v"..vo.appear..".png"
		acTitle =  getlocal("activity_mmpy_title_v"..vo.appear)
		tabTb = {getlocal("ac_mmpy_tab1_v" .. vo.appear),getlocal("ac_mmpy_tab2_v" .. vo.appear),getlocal("ac_mmpy_tab3_v" .. vo.appear)}
		openDialog = acMmpyDialog:new()
	elseif key=='cssx' then
        addIconStr = "ac_cssx_icon.png"
        openDialog = acCssxDialog
        acTitle = getlocal("ac_cssx_title")
		tabTb = {getlocal("ac_cssx_tab1"),getlocal("ac_cssx_tab2")}
	elseif key=="xymm" then
		local vo = acXymmVoApi:getAcVo()
		addIconStr = "ac_xymm_icon.png"
		acTitle =  getlocal("acXymm_title")
		tabTb = {}
		openDialog = acXymmDialog
	elseif key=="hwlk" then 
        local vo = acHwlkVoApi:getAcVo()
		acTitle =  getlocal("ac_hwlk_title")
		addIconStr = "acHwlkIcon.png"
		tabTb = {getlocal("ac_hwlk_tab1"),getlocal("ac_hwlk_tab2")}
		openDialog = acHwlkDialog
	elseif key=='fyjh' then
        addIconStr = "ac_fyjh_icon.png"
        openDialog = acFyjhDialog
        acTitle = getlocal("activity_fyjh_title")
    elseif key=="fknd" then
		local vo = acFkndVoApi:getAcVo()
		addIconStr = "ac_fknd_icon.png"
		acTitle =  getlocal("acFknd_title")
		tabTb = {}
		openDialog = acFkndDialog
    elseif key=='fmhd' then
        addIconStr = "ac_fyjh_icon.png"
        openDialog = acLoggingDialog
        acTitle = ""
	elseif key=='jdgf' then
        addIconStr = "ac_jdgf_icon.png"
        openDialog = acJdgfDialog
        acTitle = getlocal("activity_jdgf_title")
	elseif key=="mmmy" then
        addIconStr = "ac_mmmy_icon.png"
        openDialog = acMmmyDialog
		local vo = acMmmyVoApi:getAcVo()
        acTitle = vo and getlocal("acMmmy_title_v"..vo.version) or getlocal("acMmmy_title_v1")
		tabTb = {getlocal("acMmmy_tab1"),getlocal("acMmmy_tab2")}
	elseif key=='hdsg' then
        addIconStr = "ac_hdsg_icon.png"
        openDialog = acHdsgDialog
        acTitle = getlocal("activity_hdsg_title")
		tabTb = {getlocal("ac_hdsg_tab1"),getlocal("ac_hdsg_tab2")}
	elseif key=="bzld" then
        addIconStr = "ac_bzld_icon_v1.png"
        openDialog = acBzldDialog
		local vo = acBzldVoApi:getAcVo()
        acTitle = vo and getlocal("activity_bzld_title_v"..vo.version) or getlocal("activity_bzld_title_v1")
		tabTb = {getlocal("ac_bzld_tab1_v"..vo.version),getlocal("ac_bzld_tab2_v"..vo.version)}
	elseif key=="qxzz" then
        addIconStr = "ac_qxzz_icon_v1.png"
        openDialog = acQxzzDialog
		local vo = acQxzzVoApi:getAcVo()
        acTitle = vo and getlocal("activity_qxzz_title_v"..vo.appear) or getlocal("activity_qxzz_title_v1")
		tabTb = {getlocal("ac_qxzz_tab1_v"..vo.appear),getlocal("ac_qxzz_tab2_v"..vo.appear)}
	elseif key=="qdjm" then
        addIconStr = "ac_qdjm_icon_v1.png"
        openDialog = acQdjmDialog
		local vo = acQdjmVoApi:getAcVo()
        acTitle = vo and getlocal("activity_qdjm_title_v"..vo.appear) or getlocal("activity_qdjm_title_v1")
		tabTb = {getlocal("ac_qdjm_tab1_v"..vo.appear),getlocal("ac_qdjm_tab2_v"..vo.appear)}
	elseif key=="jwdj" then
        addIconStr = "ac_jwdj_icon_v1.png"
        openDialog = acJwdjDialog
		local vo = acJwdjVoApi:getAcVo()
        acTitle = vo and getlocal("activity_jwdj_title_v"..vo.appear) or getlocal("activity_jwdj_title_v1")
		tabTb = {}
	elseif key=="hpxj" then
		addIconStr = "ac_hpxj_icon.png"
        openDialog = acHpxjDialog
		local vo = acHpxjVoApi:getAcVo()
        acTitle = getlocal("activity_hpxj_title")
		tabTb = {getlocal("ac_hpxj_tab1"),getlocal("ac_hpxj_tab2")}
	elseif key=='hymz' then
        addIconStr = "ac_hymz_icon.png"
        openDialog = acHymzDialog
        acTitle = getlocal("activity_hymz_title")
	elseif key=="yxcb" then
		acIconUrl = "blueBg.png"
		addIconStr = "ac_yxcb_icon_v"..acYxcbVoApi:getVersion()..".png"
        openDialog = acYxcbDialog
        acTitle = getlocal("activity_yxcb_title_v"..acYxcbVoApi:getVersion())
	elseif key=="ksdb" then
        addIconStr = "ac_ksdb_icon_v1.png"
        openDialog = acKsdbDialog
		local vo = acKsdbVoApi:getAcVo()
        acTitle = vo and getlocal("activity_ksdb_title_v"..vo.appear) or getlocal("activity_ksdb_title_v1")
		tabTb = {getlocal("ac_ksdb_tab1_v"..vo.appear),getlocal("ac_ksdb_tab2_v"..vo.appear)}
	elseif key=="ccmz" then
        addIconStr = "ac_ccmz_icon_v1.png"
        openDialog = acCcmzDialog
		local vo = acCcmzVoApi:getAcVo()
        acTitle = vo and getlocal("activity_ccmz_title_v"..vo.appear) or getlocal("activity_ccmz_title_v1")
		tabTb = {getlocal("ac_ccmz_tab1_v"..vo.appear),getlocal("ac_ccmz_tab2_v"..vo.appear),getlocal("ac_ccmz_tab3_v"..vo.appear)}
	elseif key=="xyggq" then
		addIconStr = "ac_xyggq_icon_v1.png"
		openDialog = acXyggqDialog
		local vo = acXyggqVoApi:getAcVo()
		acTitle = vo and getlocal("activity_xyggq_title_v"..vo.appear) or getlocal("activity_xyggq_title_v1")
		tabTb = {getlocal("ac_xyggq_tab1_v"..vo.appear),getlocal("ac_xyggq_tab2_v"..vo.appear)}
	elseif key=='twld' then
        addIconStr = "ac_twld_icon.png"
        openDialog = acTwldDialog
        acTitle = getlocal("activity_twld_title")
		tabTb = {getlocal("ac_twld_tab1"),getlocal("ac_twld_tab2")}
	elseif key=='jtyf' then
        addIconStr = "ac_jtyf_icon.png"
        openDialog = acJtyfDialog
        acTitle = getlocal("activity_jtyf_title")
		tabTb = {getlocal("ac_jtyf_tab1"),getlocal("ac_jtyf_tab2")}
	end

	local dialogInfo = {acTitle=acTitle, acIconUrl=acIconUrl, openDialog=openDialog, tabTb=tabTb, addIconStr=addIconStr, addIconScale=addIconScale,addIcon=addIcon, isNew=isNew}
	if G_checkSwitchOpen("acLoadPlist") then
		self.dialogTb[key] = dialogInfo
	end
	return dialogInfo
end

--self:addPlist(活动key， 是否高清， 图片的文件地址})
function activityAndNoteDialog2:initPlist()
	self.acNeedPlistTb = {}
	self.dataTb={}
	self:addPlist("dayRecharge", true, {"public/acBaifudali.pvr.ccz"})
	self:addPlist("bindDayRecharge", true, {"public/acBind_dayrecharge.png"})
	self:addPlist("bindTotalRecharge", true, {"public/acBind_totalrecharge.png"})
	self:addPlist("bindcontinueRecharge", true, {"boatImage/mainUi/activity/acBindIcons.pvr.ccz"})
	self:addPlist("bindrestricted", true, {"boatImage/mainUi/activity/acBindIcons.pvr.ccz"})
	self:addPlist("armorUp", true, {"boatImage/mainUi/activity/acBindIcons.pvr.ccz","boatImage/mainUi/activity/speedupDiscImage.pvr.ccz","public/allianceWar2/allianceWar2.pvr.ccz"})
	self:addPlist("armorCollect", true, {"boatImage/mainUi/activity/acBindIcons.pvr.ccz","boatImage/mainUi/activity/speedupDiscImage.pvr.ccz","public/allianceWar2/allianceWar2.pvr.ccz","public/acTopBkg.png","public/acPersonnalCzheckPoint.png","public/acSevendays.png"})
	self:addPlist("armorRestricted", true, {"public/acSuperEquipEvent.png","boatImage/mainUi/activity/speedupDiscImage.pvr.ccz","public/acArmorIcon.png"})
	self:addPlist("armorStreng", true, {"public/acSuperEquipEvent.png","boatImage/mainUi/activity/speedupDiscImage.pvr.ccz","public/acArmorIcon.png"})
	self:addPlist("luckcard", true, {"public/acLuckyPoker.png"})
	self:addPlist("hothero", true, {"public/acHotHero.png"})
	self:addPlist("silentHunter", true, {"boatImage/pressedPkg/newUI_image/newAllianceImage.pvr.ccz","public/acSilentHunterIcon.png","public/acTopBkg.png"})
    self:addPlist("userreturn", true, {"boatImage/mainUi/activity/activitySomeIcons.pvr.ccz"})
    self:addPlist("zongzizuozhan", true, {"boatImage/mainUi/activity/acDragonBFImages.pvr.ccz"})
    self:addPlist("chaowuplan", true, {"public/superEquip/superEquip_image_1.pvr.ccz","public/superEquip/superEquip_image_2.pvr.ccz","public/acWaWaJi.png","public/acTopBkg.png"})
    self:addPlist("xuanshangtask", true, {"public/acSuperEquipEvent.png","public/acRewardTask.png"})
    self:addPlist("catchmouse", true, {"public/acTopBkg.png","public/acCatchMouse.png","public/acOrgiasticday.png"})
    -- if acLighttowerVoApi then
	--     local vo=acLighttowerVoApi:getAcVo()
	--    	if vo and vo.version and (vo.version==1 or vo.version==3 or vo.version==5) then
	--    		self:addPlist("lighttower", true, {"public/acTopBkg.png","public/acLighttower.png"})
	--    	else
	--    		self:addPlist("lighttower", true, {"public/acTopBkg.png","public/acLighttower_v2.png"})
	--    	end
	-- end
    self:addPlist("collect", true, {"public/acTopBkg.png","public/expeditionImage.png","public/acCollect.png"})
    self:addPlist("equipSearch", true, {"public/acCollect.png", "public/acEquipSearch_new.png"})
    self:addPlist("pjyz", true, {"public/acTopBkg.png","public/acPjyz.png"})
    self:addPlist("heroelection", true, {"public/acTopBkg.png","public/expeditionImage.png","public/acHeroelection.png"})
    self:addPlist("alientask", true, {"public/acTopBkg.png","public/acAlientask.png"})
    self:addPlist("aliencampsite", true, {"public/aliencampsite.png","public/acTopBkg.png","public/acOpenYear.png","public/aliencampsite2.png"})
    self:addPlist("epichero", true, {"public/expeditionImage.png","public/acHeroelection.png"})
    self:addPlist("huoxianmingjiang", true, {"public/aliencampsite.png","public/expeditionImage.png","public/acHeroelection.png"})
    self:addPlist("docksupervisor", true, {"public/acTopBkg.png","public/acdsvr.png"})
    self:addPlist("orgiasticday", true, {"public/acDouble11.png","public/acOrgiasticday.png"})
    self:addPlist("beerfestival", true, {"public/acTopBkg.png","public/acBeerDay.png","public/acjjqf.png","public/signTotal/signTotalImage.pvr.ccz"})
    self:addPlist("allianceshare", true, {"public/acTopBkg.png","public/acAllianceshare.png"})
    self:addPlist("gqlh", true, {"public/daily_task_image_2016.pvr.ccz","public/expeditionImage.png","public/acTopBkg.png","public/acGqlh.png","public/avtImages2.pvr.ccz"})
    self:addPlist("wqyf", true, {"public/acWqyf.png","public/acWqyf2.png","boatImage/pressedPkg/newUI_image/newAllianceImage.pvr.ccz"})
    -- self:addPlist("jjhd", true, {"boatImage/pressedPkg/new_image_battle.png","public/acJjhd.png","public/acOpenYear.png","public/daily_task_image_2016.pvr.ccz","public/expeditionImage.png","public/acCollect.png","public/acTopBkg.png"})
    self:addPlist("jjhd", true, {"public/acJjhd.png","public/acOpenYear.png","public/daily_task_image_2016.pvr.ccz","public/expeditionImage.png","public/acCollect.png","public/acTopBkg.png"})
    self:addPlist("cpkz", true, {"public/acTopBkg.png","public/acBind_totalrecharge.png"})
    self:addPlist("anniversary2", true, {"public/acWqyf.png","public/acTopBkg.png","public/acAnniversary2.png","public/acGqlh.png","public/player/playerPhotoChange.png","public/expeditionImage.png"})
    self:addPlist("jpbl", true, {"public/acJpbl.png","boatImage/pressedPkg/newBattleImage3.png",})
    self:addPlist("wsjkh", true, {"public/acTopBkg.png","public/acBeerDay.png","public/acwsjkh2.png","boatImage/mainUi/activity/speedupDiscImage.pvr.ccz","public/acHalloweenImage.png","public/expeditionImage.png"})
    self:addPlist("zjmgc", true, {"public/acTopBkg.png","public/acdsvr.png","public/aczjmgc.png"})
    self:addPlist("sgshop", true, {"public/acTopBkg.png","public/acDouble11.png","public/acSgshop.png"})
    self:addPlist("thanksgiving", true, {"boatImage/mainUi/activity/speedupDiscImage.png","public/acThanksGiving.png","public/acTopBkg.png","public/acWsjkh.png","public/acWqyf.png"})
    self:addPlist("demining", true, {"public/acTopBkg.png","public/acdsvr.png","public/acDeminig.png"})
    self:addPlist("ghost", true, {"public/acTopBkg.png","public/acdsvr.png","boatImage/mainUi/activity/acMonthlysign.pvr.ccz","public/acGhost.png"})
    self:addPlist("sevendays", true, {"public/acSevendays.png"})
    self:addPlist("dresstree", true, {"public/acdsvr.png","public/acDresstree.png","public/acBeerDay.png"})
    self:addPlist("snowman", true, {"public/acTopBkg.png","public/acdsvr.png","public/acWsjkh.png","public/acSnowman.png","public/acjtczyl.png"})
    self:addPlist("luckybag", true, {"public/aliencampsite2.png","public/ac_germancard.png","public/acdsvr.png","public/acTopBkg.png","public/acLuckybag.png","public/acWsjkh.png"})
    self:addPlist("armorshop", true, {"public/acTopBkg.png","public/acArmorshop.png","public/acDouble11.png","public/acLighttower.png"})
    self:addPlist("feedback", true, {"public/acFeedback.png","public/acTopBkg.png","public/acAllianceshare.png","boatImage/mainUi/activity/speedupDiscImage.png"})
    self:addPlist("lxxf", true, {"public/acTopBkg.png","public/acLxxf.png","public/acGqlh.png"})
    self:addPlist("redbagback", true, {"public/acTopBkg.png","public/acRedbagback.png","public/acCollect.png"})
    self:addPlist("heart", true, {"public/acTopBkg.png","public/acCollect.png","public/acHeart.png"})
    self:addPlist("hfdz", true, {"public/acTopBkg.png","public/acRedbagback.png","public/achfdz.png"})
    self:addPlist("seadrill", true, {"public/acTopBkg.png","public/acSeadrill.png","public/acdsvr.png"})
    self:addPlist("happyday", true, {"public/acChunjiepansheng.png","public/acCollect.png","public/acHappyday.png","public/acTopBkg.png","public/acTzdhImages.png","public/acBaijiImages.pvr.ccz"})
    self:addPlist("medal", true, {"public/acMedal.png","public/acRedbagback.png","public/achfdz.png"})
    self:addPlist("jzxl", true, {"public/acTopBkg.png","public/expeditionImage.pvr.ccz","public/acjzxl.png","public/acdsvr.png"})
    self:addPlist("bzdh", true, {"public/acTopBkg.png","public/acCollect.png","public/acBzdh.png","public/acHeroelection.png","public/expeditionImage.pvr.ccz"})
    self:addPlist("germancard", true, {"public/acTopBkg.png","public/ac_germancard.png","public/achfdz.png","public/acHappyday.png"})
    self:addPlist("jewelfactory", true, {"public/acTopBkg.png","public/acdsvr.png","public/acJewelfactory.png"})
    if acDresshatVoApi then
	    local vo=acDresshatVoApi:getAcVo()
	    if(vo)then
	    	if vo.appear and vo.appear==1 then
		   		self:addPlist("dresshat", true, {"public/acDresshat.png","public/acGqlh.png","public/acAnniversary2.png","public/daily_task_image_2016.pvr.ccz"})
		   	else
		   		self:addPlist("dresshat", true, {"public/acDresshat_v2.png","public/acGqlh.png","public/acAnniversary2.png","public/acBeerDay.png","public/daily_task_image_2016.pvr.ccz"})
		   	end
	    end
	end
    self:addPlist("levelopen", true, {"public/acBaijiImages.pvr.ccz","public/ac_germancard.png","public/allianceDomain/allianceDomainActive.pvr.ccz","public/acHappyday.png","public/acAnniversary2.png"})
    self:addPlist("dresshat", true, {"public/acDresshat.png","public/acAnniversary2.png","public/acGqlh.png"})
    self:addPlist("shoot", true, {"public/acTopBkg.png","public/acShoot.png","public/acCollect.png"})
    self:addPlist("foolday2018", true, {"public/acTopBkg.png","public/achfdz.png","public/acBeerDay.png","public/acyurenjie.png","public/acLighttower.png","public/acmidautumn_images.png"})
    self:addPlist("fightRank", true, {"public/acFightRank.png","public/acPersonnalCzheckPoint.png"})
    self:addPlist("personalCheckPoint", true, {"public/ac_germancard.png","public/acAllianceshare.png","public/acRedbagback.png","public/acFightRank.png","public/acPersonnalCzheckPoint.png"})
    self:addPlist("gemwheel", true, {"public/acGemwheel.png"})
   	self:addPlist("safeend", true, {"public/acTopBkg.png","public/acCollect.png","public/acSafeend.png","public/acCatchMouse.png"})
    self:addPlist("concharge", true, {"boatImage/mainUi/activity/acMonthlysign.pvr.ccz","public/acConcharge/acConcharge.png","public/acTopBkg.png","boatImage/mainUi/activity/speedupDiscImage.pvr.ccz","public/allianceWar2/allianceWar2.pvr.ccz"})
    self:addPlist("goodsproce", true, {"public/acGoodsproce.png","public/acCollect.png"})
   	self:addPlist("laborday", true, {"public/acLaborday.png","public/acTopBkg.png","public/taskTab3Img.png","public/acFightRank.png","public/acOrgiasticday.png","public/acDouble11.png","public/acCatchMouse.png","boatImage/mainUi/activity/acMonthlysign.pvr.ccz"})
   	self:addPlist("xpzp", true, {"public/acCollect.png","public/acXpzp.png",})
   	self:addPlist("aliencard", true, {"public/acCollect.png","public/acXpzp.png","public/acAliencard.png"})
   	-- self:addPlist("czzj", true, {"public/acCollect.png","public/acCzzj.png"})
   	self:addPlist("zjdz", true, {"public/acTopBkg.png","public/acRedbagback.png","public/achfdz.png","public/aczjdz_new.pvr.ccz"})
   	self:addPlist("flyskill", true, {"public/acCollect.png","public/acXpzp.png","public/acFlyskill.png"})
    self:addPlist("ljtscz", true, {"public/acSjb.png"})
    self:addPlist("ljczsjb", true, {"public/acSjb.png"})
    self:addPlist("unitepower", true, {"public/acTopBkg.png","public/acSgshop.png","public/acup.png","public/acFightRank.png","public/achfdz.png","boatImage/mainUi/activity/acMonthlysign.pvr.ccz"})
   	self:addPlist("dragonboat", true, {"public/acDragonboat.png","public/acGoodsproce.png","public/acCollect.png","public/acXpzp.png","public/acFlyskill.png","public/acSafeend.png"})
   	self:addPlist("abjb", true, {"public/acAbjb.png","public/acCollect.png","public/acFlyskill.png"})
   	self:addPlist("bsmz", true, {"public/achfdz.png","public/acBsmz.png"})
    self:addPlist("pjdhk", true, {"public/acFlyskill.png","public/acPjdhk.png"})
   	self:addPlist("cpkznew", true, {"public/acCpkznew.png","public/acFlyskill.png","public/acAllianceshare.png"})
    self:addPlist("xscz", true, {"public/acxscz.png"})
    self:addPlist("cleanmirror", true, {"public/acCollect.png","public/acXpzp.png","public/acCleanmirror.png","public/acFlyskill.png"})
   	self:addPlist("jtzg", true, {"public/acTopBkg.png","public/acxscz.png","public/achfdz.png","public/aczjdz_new.pvr.ccz","public/acJtzg.pvr.ccz","public/acZzjx2V2/acZzjx2V9_1.pvr.ccz","public/acBbw/acBbwImages2021.pvr.ccz","public/seaDrillWar/seaDrillWar.pvr.ccz"})
    self:addPlist("fjjnbhjh", true, {"public/superEquip/superEquip_image_1.pvr.ccz","public/superEquip/superEquip_image_2.pvr.ccz","public/acWaWaJi.png","public/acTopBkg.png","public/acFlyskill.png","public/acCpkznew.png","public/acxscz.png","public/acAllianceshare.png"})
    self:addPlist("bsjy", true, {"public/acBsjy.png","public/acFlyskill.png","public/acCleanmirror.png","public/acCollect.png","public/acAnniversary2.png"})
   	self:addPlist("chdl", true, {"public/acWqyf.png","public/acGoodsproce.png","public/acChdl.png","public/acWaWaJi.png","public/acCleanmirror.png"})
	self:addPlist("jxyds", true, {"public/acJxyds.png","public/acFlyskill.png","public/acxscz.png","public/acCpkznew.png","public/acPjdhk.png","public/acAnniversary2.png","public/acGerrecall.png","public/acAllianceshare.png"})
   	self:addPlist("jhxg", true, {"public/acPjdhk.png","public/acCpkznew.png","public/acDouble11.png","public/acJhxg.png","public/acJxyds.png"})
   	self:addPlist("hyhx", true, {"public/acHyhx.png","public/acJtzg.pvr.ccz","public/achfdz.png","public/acHyhx2.png"})
   	self:addPlist("djjy", true, {"public/acFlyskill.png","public/acDjjy.png","public/acGqlh.png","public/daily_task_image_2016.pvr.ccz","public/acPjdhk.png"})
   	self:addPlist("gsgc", true, {"public/acGsgc.png","public/acFlyskill.png","public/acXpzp.png","public/acGqlh.png","public/acCleanmirror.png","public/acCollect.png","public/acTzdhImages.png","public/signTotal/signTotalImage.pvr.ccz","public/acNszbImages.pvr.ccz"})
   	self:addPlist("tyczsd", true, {"public/acFlyskill.png","public/acFightRank.png","public/acPjdhk.png","public/acTyczsd.png","public/acCpkznew.png","public/acJhxg.png"})
   	self:addPlist("jqqf", true, {"public/acxscz.png","public/acmidautumn_images.png","public/acjjqf.png","public/acdsvr.png","public/achzdl.png"})
   	self:addPlist("yxclt", true, {"public/acFlyskill.png","public/acXpzp.png","public/acCollect.png","public/acYxclt.png"})
   	self:addPlist("qflx2018", true, {"public/acFengniaolaixi.png","public/acOpenYear.png","public/acQflx2018.png","public/acdsvr.png"})
   	self:addPlist("nationalday2018", true, {"public/acOpenYear.png","public/acBind_totalrecharge.png","public/acNationalday2018.png","public/achqwy.png","public/acFqdzz.png","public/acZlhk/acZlhkImages.pvr.ccz","public/daily_task_image_2016.pvr.ccz"})
   	self:addPlist("VIPlb", true, {"public/acVIPlb.png"})
   	self:addPlist("luckcard2018", true, {"public/acLuckyPoker.png","public/acLuckyCard2018.png"})
   	self:addPlist("pdd", true, {"public/acFlyskill.png","public/acPdd.png",})
   	self:addPlist("double112018", true, {"public/acTopBkg.png","public/acDouble11.png","public/acSgshop.png","public/acDouble112018.png","public/ac_germancard.png"})
   	self:addPlist("zjbjd", true, {"public/acZjbjd.png","public/acCollect.png","public/acAllianceshare.png","public/acXpzp.png","public/acFlyskill.png","public/acxscz.png","public/acAnniversary2.png","public/acGqlh.png","public/daily_task_image_2016.pvr.ccz"})
   	self:addPlist("zjsd", true, {"public/acFqdzz.png","public/acBsjy.png","public/acFlyskill.png","public/acxscz.png","public/acZjsd.png","public/acAllianceshare.png"})
   	self:addPlist("hljf", true, {"public/achljf.png","public/achljf2.png"})
   	self:addPlist("jrhd", true, {"public/achfdz.png","public/acCatchMouse.png","public/acGoodsproce.png","public/acjrhd.png"})
   	self:addPlist("jtzksd", true, {"public/acBind_totalrecharge.png","public/acjtzksd.png","public/acDouble112018.png","public/acPdd.png"})
   	self:addPlist("gejpt", true, {"public/acxscz.png","public/acDjjy.png","public/acPdd.png","public/acFlyskill.png","public/acAnniversary2.png","public/acDouble112018.png","public/acCollect.png","public/acAllianceshare.png","public/acXpzp.png"})
   	self:addPlist("mlqk", true, {"public/acjtzksd.png","public/acDouble112018.png","public/acCatchMouse.png","public/acMlqk.png"})
   	self:addPlist("xyjl", true, {"public/acXyjl.png","public/acZjbjd.png","public/acAnniversary2.png","public/acDjjy.png","public/acAllianceshare.png","public/player/playerPhotoChange.png"})
   	self:addPlist("cztg", true, {"public/acCztg.png","public/acDjjy.png","public/acXyjl.png","public/acAllianceshare.png","public/acAnniversary2.png"})
   	self:addPlist("vipkh", true, {"public/acVipkh.png","public/ac_germancard.png","public/acDjjy.png","public/acjtzksd.png","public/acDouble112018.png"})
   	self:addPlist("sdrl", true, {"public/acFlyskill.png","public/acGqlh.png","public/acGsgc.png","public/acBsjy.png","public/acZjbjd.png","public/acXyjl.png","public/acSdrl.png","public/acAnniversary2.png","public/acDjjy.png"})
   	self:addPlist("sccz", true, {"public/acOpenYear.png","public/acSdrl.png","public/acDouble112018.png","public/acFzjk.png","public/acDjjy.png","public/acAnniversary2.png","public/acPdd.png"})
   	self:addPlist("lphm", true, {"public/acSjb.png","public/acXpzp.png","public/acPdd.png","public/aclphm.png"})
   	self:addPlist("fzjk", true, {"public/acFzjk.png","public/acGemwheel.png"})
   	self:addPlist("bjbz", true, {"public/player/playerPhotoChange.png","public/acAllianceshare.png","public/acBjbz.png","public/acFlyskill.png","public/acAliencard.png","public/acDjjy.png","public/acAnniversary2.png","public/acXyjl.png","public/acGqlh.png","public/acXpzp.png","public/acCollect.png"})
   	self:addPlist("zbxljj", true, {"public/acAnniversary2.png","public/acZbxljj.png","public/acFlyskill.png","public/acXyjl.png","public/acDjjy.png","public/acAllianceshare.png"})
   	self:addPlist("jhsr", true, {"public/acPjdhk.png","public/acCpkznew.png","public/acDouble11.png","public/acJxyds.png","public/acup.png","public/acVipkh.png"})
   	self:addPlist("nhsc", true, {"public/acyurenjie.png","public/acNhsc.png","public/acFlyskill.png","public/acXyjl.png","public/acDjjy.png"})
   	self:addPlist("zysc", true, {"public/aczysc.png"})
	self:addPlist("qgjz", true, {"public/acqgjz.png","public/acFzjk.png","public/acPdd.png","public/acPjdhk.png","public/acBaijiImages.pvr.ccz","public/acDouble112018.png","public/acHeroelection.png","boatImage/mainUi/activity/acMonthlysign.pvr.ccz","public/newYearImages.pvr.ccz", "public/heroMinister.png"})
   	self:addPlist("hlddp", true, {"public/acCleanmirror.png","public/acHlddp.png","public/acPdd.png","public/acDouble112018.png","public/acDjjy.png","public/acSdrl.png","public/acXyjl.png"})
   	self:addPlist("hzdl", true, {"public/acXyjl.png","public/acjtzksd.png","public/acDjjy.png","public/achzdl.png","public/acJpbl.png","public/acPdd.png"})
   	self:addPlist("smpm", true, {"public/acXyjl.png","public/acPdd.png","public/achzdl.png","public/acmidautumn_images.png","public/acsmpm.png"})
   	self:addPlist("xhlb", true, {"public/acPjdhk.png","public/achzdl.png","public/acSdrl.png","public/acxhlb.png"})
   	self:addPlist("nlgc", true, {"public/acjtzksd.png","public/acDouble112018.png"})
   	self:addPlist("xuyuanlu", true, {"public/acXuyuanlu.pvr.ccz","public/acXuyuanlu2.png"})
   	self:addPlist("jjzz", true, {"public/acCatchMouse.png","public/acjjzz.png","public/acDjjy.png","public/acXyjl.png"})
   	self:addPlist("hqwy", true, {"public/achqwy.png","public/acDjjy.png","public/acXyjl.png"})
   	-- self:addPlist("cwdfs", true, {"public/acCwdfs/acCwdfsImage.pvr.ccz","public/acDouble112018.png","public/aliencampsite2.png","public/acCatchMouse.png","public/acXyjl.png","boatImage/mainUi/activity/acMonthlysign.pvr.ccz"})
    self:addPlist("xpdh", true, {"public/acCatchMouse.png","public/achzdl.png","public/acGerrecall.png","public/avtImages2.pvr.ccz","public/acryml.png","public/acpfzm.png"})
    self:addPlist("syzs", true, {"public/achqwy.png","public/acsyzs.png"})
    self:addPlist("yhhz", true, {"public/acyhhz.png","public/acsyzs.png"})
    self:addPlist("zjzb", true, {"public/acjtzksd.png","public/acPdd.png","public/acDouble112018.png","public/achzdl.png","public/aczjzb.png","public/acryml.png","public/acyhhz.png"})
	self:addPlist('xrqd', true, {"public/acxrqd.png","public/acjtzksd.png","public/achqwy.png","public/acPdd.png","public/acryml.png"})
    self:addPlist('pjzz', true, {"public/acpjzz.png", "public/acPdd.png","public/acDouble112018.png","public/acjtzksd.png","public/acCatchMouse.png","public/acryml.png","public/aliencampsite2.png"})
    self:addPlist('siren', true, {'public/acsiren.png'})
    self:addPlist('zglb', true, {"public/acyhhz.png","public/aczglb.png","public/acDouble112018.png"})
    self:addPlist('wlh', true, {"public/acPdd.png","public/acpfzm.png","public/acwlh.png","public/acDiancitanke.png","public/achdlz.png"})
    self:addPlist('jtczyl', true, {'public/acjtczyl.png'})
    self:addPlist("zlhk",true,{"public/acDouble112018.png","public/acZlhk/acZlhkImages.pvr.ccz","public/acPjdhk.png","public/acjtzksd.png","public/acLuckyCard2018.png","public/acFqdzz.png"})
    self:addPlist("wlzcm",true,{"public/acBjbz.png","public/acWlzcm/acWlzcm.pvr.ccz","public/acCollect.png","public/acFlyskill.png","public/acLuckyCard2018.png"})
    self:addPlist('wnxp', true, {"public/acwnxp/acWnxpImages.pvr.ccz","public/acwnxp/acWnxpImages2.png","public/acwnxp/acWnxpImages3.png","public/acwnxp/acWnxpImages4.png","public/acwnxp/acWnxpImages5.pvr.ccz","public/acwnxp/acWnxpAcImages.png","public/achzdl.png",'public/acjtczyl.png',"public/mergedShopImages.pvr.ccz"})
    self:addPlist("jbtb",true,{"public/acjbtb/acjbtb.png","public/acjbtb/acjbtbAcImage.pvr.ccz"})
    self:addPlist('sqhx', true, {'public/acAnniversary3.png','public/acsqhx.png'})
    self:addPlist('ypgf', true, {'public/acYpgfImage.pvr.ccz','public/acYpgfAc.pvr.ccz',"public/heroMinister.png"})
    self:addPlist('sjhx', true, {"public/acSjhx/acSjhxImage1.pvr.ccz","public/acSjhx/acSjhxImage2.pvr.ccz","public/acjjzz.png"})
    self:addPlist('jblb', true, {'boatImage/mainUi/activity/jblb/acJblbImages.pvr.ccz'})
    self:addPlist('nyx', true, {'public/acNyxImages.pvr.ccz',"public/newYearImages.pvr.ccz", "public/achhjj.png"})
	self:addPlist('nszb', true, {'public/acNszbImages.pvr.ccz'})
    self:addPlist('tzdh', true, {"public/acTzdhImages_v2.png"})
	self:addPlist('fgtx', true, {"public/acfgtx.png","public/acFgtxV2.png"})
	-- 云春游第二版的图集
	-- if acYcyVoApi then
	--     local vo=acYcyVoApi:getAcVo()
	--    	if vo and vo.version and vo.version>=2 then
	--    		self:addPlist("ycy", true, {"public/acYcy/acYcyImageV2.png"})
	--    	end
	-- end
    self:addPlist('qhpd', true, {"public/acqhpd.png", "public/acfgtx.png","public/acyhhz.png"})
    self:addPlist('qshy', true, {"public/acpjzz.png", "public/acqshy.png", 'public/acNszbImages.pvr.ccz','public/acjtczyl.png'})
	self:addPlist('fgql', true, {'public/acFgqmImage.png',"public/acGejpt.pvr.ccz"})
	self:addPlist('cypw', true, {'public/accypw.png','public/achqwy.png','public/acChunjiepansheng.png'})
    self:addPlist('aiyf', true, {'public/acAiyfImage.png',"public/acryml.png"})
	self:addPlist('hhjj', true, {"public/achhjj.png","public/acpfzm.png"})
	if acHhjjVoApi then
	    local vo=acHhjjVoApi:getAcVo()
	   	if vo and vo.version and vo.version==2 then
	   		self:addPlist("hhjj", true, {"public/achhjj_v2.png", "public/aczglb.png"})
	   	end
	end
    self:addPlist('ainlt', true, {"public/achhjj.png","public/acjtzksd.png", "public/heroMinister.png", "public/acainlt.png", "public/acainlt2.png", "public/aiTroops/aiTroops_ship_new.png"})
    self:addPlist('jzzz', true, {"public/acainlt.png", "public/achhjj.png", "public/acJzzz.png", "public/acjzzz2.png", "public/aczglb.png", "public/heroMinister.png"})
	self:addPlist('wnmh', true, {"public/acWnmh/acWnmhImage1.png","public/acyhhz.png","public/acFzjk.png","public/acLuckyCard2018.png"})
    self:addPlist('hgwj', true, {"public/acHgwj/acHgwjImages1.png", "public/acfgtx.png", "public/acup.png", "public/achfdz.png"})
    self:addPlist('zcrw', true, {"public/acZcrw/acZcrwImages1.png", "public/heroMinister.png", "public/acjtczyl.png", "public/acLuckyCard2018.png", 'public/acNszbImages.pvr.ccz'})
	self:addPlist('tbdzz', true, {"public/acTbtzz/acTbdzzImages2.pvr.ccz","public/acTbtzz/acTbdzzImages.png", "public/heroMinister.png", "public/acZcrw/acZcrwImages1.png", "public/acNszbImages.pvr.ccz", "public/achhjj.png"})
    self:addPlist('jtkcd', true, {"public/achhjj.png","public/acjtczyl.png","public/acJtkcd/acJtkcdImage.png","public/acJtkcd/acJtkcdImage1.png", "public/acFqdzz.png","public/acZlhk/acZlhkImages.pvr.ccz", "public/acYpgfImage.pvr.ccz", "public/player/playerPhotoChange.png", "public/heroMinister.png",})
    self:addPlist('flzb', true, {"public/acCpkznew.png","public/aczglb.png","public/acXyjl.png","public/acjtzksd.png","public/achhjj.png","public/acryml.png", "public/acflzb.png"})
    -- self:addPlist('xwtb', true, {"public/acXwtb/acXwtb.png", "public/acXwtb/acXwtb2.pvr.ccz", "public/achhjj.png", "public/acyhhz.png", "public/acjtczyl.png"})
	self:addPlist('mjcs', true, {"public/acMjcs/acMjcs.png", "public/acjtczyl.png", "public/acLuckyCard2018.png", "public/achhjj.png"})
	--self:addPlist('znjy', true, {"public/acZnjy/acZnjy.png", "public/acjtczyl.png", "public/acZnjy/acZnjy2.png"})
	self:addPlist('wrtg', true, {"public/acWrtg/acWrtg.png", "public/acWnmh/acWnmhImage1.png", "public/acjtczyl.png", "public/heroMinister.png", "public/achhjj.png", "public/aczglb.png", "public/acAnniversary5/wxtmImages.png"})
	self:addPlist('bsjzzz', true, {"public/achhjj.png", "public/acBsjzzz/acBsjzzz.png"})
    self:addPlist('gxhy', true, {"public/acGxhy/acGxhy.png", "public/achhjj.png", "public/acHgwj/acHgwjImages1.png", "public/acjtczyl.png", "public/acfgtx.png"})
	self:addPlist('jscs', false, {"public/acJscs/acJscs.png", "public/acjtczyl.png"})
	self:addPlist('bjwz', true, {"public/aczglb.png","public/acFqdzz.png"})
	self:addPlist('jscs2', false, {"public/acJscs/acJscs.png", "public/acjtczyl.png"})
	self:addPlist('rcxl1', true, {"public/acRcxl/acRcxl_image.pvr.ccz"})
	self:addPlist('rcxl2', true, {"public/acRcxl/acRcxl_image.pvr.ccz"})
	self:addPlist('zlcb', true, {"public/acZlcb.pvr.ccz"})
	--##autoCoder2##
end

--根据配置换外观的走着里，用来选择加载不同版本的资源
--self:addPlist(活动key， 是否高清， 图片的文件地址})
function activityAndNoteDialog2:addPlist2(key, isH, pathTb, vTb)
	local vo = activityVoApi:getActivityVo(key)
	if vo then
		if vo.appear and vTb and vTb[vo.appear] then
			local pTb=vTb[vo.appear]
			for k,v in pairs(pTb) do
				table.insert(pathTb,v)
			end
		end
		self:addPlist(key, isH, pathTb)
	end
end

function activityAndNoteDialog2:removePlist()
	for m,n in pairs(self.dataTb) do
		local pathStr = self:getPath(m)
		spriteController:removePlist(pathStr..".plist")
		spriteController:removeTexture(m)
	end
	self.dataTb={}
end

--取出文件路径，以便增加.plist后缀
function activityAndNoteDialog2:getPath(fileName)
	local startNum = 0
	if string.find(fileName,".pvr.ccz")~=nil then
		startNum = string.find(fileName,".pvr.ccz")
	elseif string.find(fileName,".png")~=nil then
		startNum = string.find(fileName,".png")
	end
	local pathStr = string.sub(fileName, 1, startNum-1)
	return pathStr
end

function activityAndNoteDialog2:addPlist(key, isH, pathTb)
	for k,v in pairs(pathTb) do
		if string.find(v, "accessoryImage2")~=nil or string.find(v, "newTopImages")~=nil
			 or string.find(v, "worldCupLiHua")~=nil then
			error(v.."\n不能在这里导入"..key)
			do return end
		end
		if string.find(v, "%.")==nil then
			error("activityAndNoteDialog2\nkey:"..key.."\n导入忘记写图片后缀了吧")
			do return end
		end
	end
	local flag = false
	if key == "jblb" then
		if acJblbVoApi and acJblbVoApi:getAllAcSize() > 0 then
			flag = true
		end
	else
		local acVo = activityVoApi:getActivityVo(key)
		if acVo then
			flag = true
		end
	end
	if flag == true then
		if self.acNeedPlistTb[key] == nil then
			self.acNeedPlistTb[key] = {}
		end
		for k,v in pairs(pathTb) do
			local vo = {}
			table.insert(vo, v)
			table.insert(vo, isH)
			table.insert(self.acNeedPlistTb[key], vo)
	    end
	end
end

function activityAndNoteDialog2:loadPlist(acKey)
	if self.acNeedPlistTb[acKey] then
		for k, v in pairs(self.acNeedPlistTb[acKey]) do
			local fileName = v[1]
			local isH = v[2]
			self.dataTb[fileName] = 1
			local pathStr = self:getPath(fileName)
			print("loadPlist : ",acKey,pathStr)
			if isH == false then
				spriteController:addPlist(pathStr..".plist")
				spriteController:addTexture(fileName)
			else
				CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
			    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
			    spriteController:addPlist(pathStr..".plist")
				spriteController:addTexture(fileName)
			    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
			    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
			end
		end
	end
end

function activityAndNoteDialog2:removeActivityPlist(acKey)
	if self.acNeedPlistTb[acKey] then
		for k, v in pairs(self.acNeedPlistTb[acKey]) do
			local fileName = v[1]
			if self.dataTb[fileName] == 1 then
				local pathStr = self:getPath(fileName)
				print("removePlist ~~~ ",pathStr)
				spriteController:removePlist(pathStr..".plist")
				spriteController:removeTexture(fileName)
			end
			self.dataTb[fileName] = nil
		end
	end
end
