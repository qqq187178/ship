allShopVoApi={
	allPropDialog = nil,	
	shopTypeTb ={},
	shopShowNameTb ={},
	subLbTb ={},
	useIconTb={},
}
function allShopVoApi:init( )
	self.shopTypeTb = {gems=1}--gems 普通商店
	self.shopShowNameTb ={gems="gem",army="sample_build_name_15",drill="drill",expe="become_expedition",seiko="awaken",feat="military_rank_battlePoint",diff="diff",race="mergeShop_race",alien="mergeShop_alien",stone="mergeShop_stone",accessory="accessory",superequip="mergeShop_superequip",tender="tender_name",armorMatrix="armorMatrix",bestMixer="bestMixer_shop_title",champion="championshipWar_title",}
end
function allShopVoApi:clear( )
	self.shopTypeTb 	= {}
	self.shopShowNameTb = {}
	self.subLbTb 		= {}
	self.alliancePShopData = {}
	self.allianceAShopData = {}
	self.allianceDShopData = {}
	self.featData 		= {}
	self.raceData       = nil
	self.accessoryData  = nil
	self.useIconTb 		= {}
end
function allShopVoApi:getCurIconSpName(selectShop)
	if SizeOfTable(self.useIconTb) == 0 then
		self.useIconTb = {gems="IconGold.png",expe="expeditionPoint.png",drill="icon_medal_sports.png",seiko="icon_awaken_fragment.png",feat="rpCoin.png",race="killRace_k_coin.png",
		alien={"IconGold.png","alien_mines1_1.png","alien_mines2_2.png"},
		stone={"alien_stone_prop_1.png","alien_stone_prop_2.png"},
	    accessory={"accessoryP8_1.png","accessoryP9_1.png","accessoryP10_1.png"},
	    superequip={"resource_r4.png","superEquip_element1.png","superEquip_element2.png","IconGold.png"},
	    tender={"tender_exp_icon.png"},
	    bestMixer={"bestMixerShopIcon.png"},
	    champion={"champ_point.png","champ_coin.png"},
	    }
	end
	return self.useIconTb[selectShop]
end
function allShopVoApi:getShopTypeByIndex(shopUseNum)
	if shopUseNum and SizeOfTable(self.shopTypeTb) > 0 then
		for k,v in pairs(self.shopTypeTb) do
			if v == shopUseNum then
				return k
			end
		end
	end
	return nil
end

--shopType 商店类型   shopSubTab商店子标签
function allShopVoApi:showAllPropDialog(layerNum,shopType,shopSubTab,callBack1)
    self:removeSelfAllDia()
    self:determineIsAllOpen()
    require "luascript/script/game/scene/gamedialog/allPropDialog"
    local shopNum = self:getShopNum(shopType)
    local td=allPropDialog:new(layerNum,shopNum,shopType,shopSubTab,callBack1)
    self.allPropDialog = td
    local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("mergeShop"),true,layerNum)
    sceneGame:addChild(dialog,layerNum)
    return td,dialog
end

function allShopVoApi:getShopNum(shopType)
	if shopType and self.shopTypeTb[shopType] then
		return	self.shopTypeTb[shopType],self.shopTypeTb
	end
	return nil , self.shopTypeTb
end

function allShopVoApi:tipIsNotShow(selectShop)--不显示！！！
	if selectShop == "gems" or selectShop == "drill" or selectShop == "expe" or selectShop =="seiko" or selectShop == "race" or selectShop == "alien" or selectShop == "accessory" or selectShop == "tender" or selectShop == "armorMatrix" or selectShop == "bestMixer" then
		return true
	end
	return false
end

function allShopVoApi:determineIsAllOpen()
	self:init()

					  -- 金币，军团，	演习，	远征，	  精工，	 军功，	异元,夺海奇兵商店,异星商店,  异星宝石,配件晶体兑换,
	-- self.shopTypeTb ={gems=1,army=2,drill=3,expe=4,seiko=5,feat=6,diff=7,race=8,alien=9,stone=10,accessory=11,}
	
	local typeIndex = 1
	if base.ifAllianceShopOpen == 1 then--军团商店开关
		typeIndex = typeIndex + 1
		self.shopTypeTb["army"] = typeIndex
	end
	if base.ifMilitaryOpen == 1 then--军事演习开关
		typeIndex = typeIndex + 1
		self.shopTypeTb["drill"] = typeIndex
	end
	if base.expeditionSwitch == 1 then--远征开关
		typeIndex = typeIndex + 1
		self.shopTypeTb["expe"] = typeIndex
	end
	if base.he == 1 then--将领装备开关 精工商店与其同步
		typeIndex = typeIndex + 1
		self.shopTypeTb["seiko"] = typeIndex
	end

	if base.rpShop == 1 then
		typeIndex = typeIndex + 1
		self.shopTypeTb["feat"] = typeIndex
	end

	if base.dimensionalWarSwitch == 1 then--异元战场开关
		typeIndex = typeIndex + 1
		self.shopTypeTb["diff"] = typeIndex
	end
	
	local isRaceShow = false
	if base.killRaceSwitch==1 and killRaceVoApi:isShowKillRace()==true then
        -- 赛季
        local season = killRaceVoApi:getSeason()
        if season>0 then
            isRaceShow = true
        end
    end
    if isRaceShow == true then
		typeIndex = typeIndex + 1
		self.shopTypeTb["race"] = typeIndex
    end

    if base.alienShopSwitch == 1 then
		typeIndex = typeIndex + 1
		self.shopTypeTb["alien"] = typeIndex
	end

	if alienWeaponStoneVoApi:checkFuncShow() == true then
		typeIndex = typeIndex + 1
		self.shopTypeTb["stone"] = typeIndex
	end

	if base.ifAccessoryOpen ==1 then
		typeIndex = typeIndex + 1
		self.shopTypeTb["accessory"] = typeIndex
	end

	if superEquipVoApi:checkIfShopIsOpen() == true then
		typeIndex = typeIndex + 1
		self.shopTypeTb["superequip"] = typeIndex
	end

	-- 超时空补给舰商店
	if base.tenderSwitch==1 then
		typeIndex = typeIndex + 1
		self.shopTypeTb["tender"] = typeIndex
	end

	-- 海兵方阵商店
	if armorMatrixVoApi:checkArmorShopOpen()==true then
		typeIndex = typeIndex + 1
		self.shopTypeTb["armorMatrix"] = typeIndex
	end

	-- 代币商店（极品融合器）
	if base.bestMixerSwitch==1 then
		typeIndex = typeIndex + 1
		self.shopTypeTb["bestMixer"] = typeIndex
	end

	--军团锦标赛商店
	if base.championshipWarSwitch == 1 and base.championshipShopNew == 1 then
		typeIndex = typeIndex + 1
		self.shopTypeTb["champion"] = typeIndex
	end

	-- G_dayin(self.shopTypeTb)
end

function allShopVoApi:getNeedrLb(shopType,subTabUseIdx)
	self:everyShopVoApiSpeicalUse(shopType)

	if shopType == "gems" then
		return getlocal("gem")..":"..playerVoApi:getGems()
	elseif shopType == "army" then
		local upDes1,upDes2
		if subTabUseIdx == 3 then
            upDes1 = getlocal("allianceDomain_myMoney").." "..(allianceDomainVoApi:getMoney() or 0)
		else
            upDes1 = getlocal("allianceShop_myDonate").." "..(allianceMemberVoApi:getCanUseDonate(playerVoApi:getUid()) or 0)
		end

		if subTabUseIdx == 2 then
			upDes2 = self:changeSubTabNeedLb(shopType,subTabUseIdx)
		else
			upDes2 = getlocal("allianceShop_tip1")
		end
		return upDes1,upDes2
	elseif shopType == "drill" then--军事演习
		local time = arenaVoApi:getRefreshTime()
		local timeStr = ""
		if time then
			timeStr=G_getDataTimeStr(time)
		end
		local nextTime = getlocal("expeditionRefreshTime",{timeStr})
		return getlocal("shamBattle_medal")..":"..(arenaVoApi:getPoint() or 0),getlocal("shamBattle_medal_des"),nextTime
	elseif shopType == "expe" then--远征积分
		local time = expeditionVoApi:getRefreshTime()
		local timeStr=""
		if time then
			timeStr = G_getDataTimeStr(time)
		end
		local nextTime = getlocal("expeditionRefreshTime",{timeStr})
		return getlocal("serverwar_my_point")..(expeditionVoApi:getPoint() or 0),getlocal("expeditionShopInfo"),nextTime
	elseif shopType == "diff" then
		local upDes2 = getlocal("dimensionalWar_shop_reset")
		if subTabUseIdx == 2 then
			upDes2 = getlocal("local_war_report_max_num",{userWarCfg.militaryrank})
		end
		return getlocal("serverwar_my_point")..(dimensionalWarVoApi:getPoint() or 0),upDes2
	elseif shopType == "seiko" then
		local propKey = heroEquipAwakeShopCfg.buyitem
		local name,pic,desc=getItem(propKey,"p")
		local id = tonumber(propKey) or tonumber(RemoveFirstChar(propKey))
		local num = bagVoApi:getItemNumId(id) or 0
		local upDes2 = getlocal(desc)
		return name.."："..num,upDes2
	elseif shopType == "feat" then--军功，

		return getlocal("rpshop_rpCoin")..tostring(FormatNumber(playerVoApi:getRpCoin())),getlocal("rpshop_rpCoinDesc")..getlocal("rpshop_sellDesc")
	elseif shopType == "race" then--夺海奇兵商店
		return getlocal("killRace_k_coin_name")..":"..FormatNumber(killRaceVoApi:getKCoinNum()),getlocal("killRace_shop_bottom_prompt")
	elseif shopType == "alien" then--异星商店
		--剩余刷新次数
        local leftTimes = alienShopCfg.refreshCount4Vip[playerVoApi:getVipLevel()+1]-alienTechVoApi:getShopBuyRefreshTimes()
        leftTimes = leftTimes<0 and 0 or leftTimes
		-- 下次刷新时间
	    local refreshTime = GetTimeStrForFleetSlot(alienTechVoApi:getAutoRefreshLeftTime())
		return  {FormatNumber(playerVoApi:getGems()),FormatNumber(alienTechVoApi:getAlienResByType("r1") or 0),FormatNumber(alienTechVoApi:getAlienResByType("r2") or 0)},
		        getlocal("alien_shop_guide_prompt"),
		        getlocal("alien_shop_buy_refresh_times",{leftTimes}),
		        getlocal("expeditionRefreshTime",{refreshTime})
	elseif shopType == "stone" then--异星宝石
		--宝石粉末，文字描述，宝石晶体
		return {FormatNumber(alienWeaponStoneVoApi:getHasCoinNum(1)),FormatNumber(alienWeaponStoneVoApi:getHasCoinNum(2))},getlocal("aw_stone_shop_desc")
	elseif shopType == "accessory" then--配件晶体兑换商店
		local propNum=accessoryVoApi:getShopPropNum()
		return {FormatNumber(propNum["p8"]),FormatNumber(propNum["p9"]),FormatNumber(propNum["p10"])},getlocal("mergeShop_accessoryDesc")
	elseif shopType == "superequip" then
		return {FormatNumber(playerVoApi:getR4()),FormatNumber(bagVoApi:getItemNumId(4001)),FormatNumber(bagVoApi:getItemNumId(4002)),FormatNumber(playerVoApi:getGems())}
	elseif shopType == "tender" then--配件晶体兑换商店
		return FormatNumber(tenderVoApi:getExp()),getlocal("tender_shop_top_desc"),nil,getlocal("tender_shop_coin_desc")
	elseif shopType == "armorMatrix" then -- 海兵方阵商店
		local leftTime = armorMatrixVoApi:getBuyCdTime()
		local leftTimeStr = ""
		if leftTime<0 then
			leftTimeStr = getlocal("armorMatrixShop_cd_time",{GetTimeForItemStrState(-leftTime)})
		else
			leftTimeStr = getlocal("armorMatrixShop_can_buy")
		end
		return leftTimeStr,getlocal("armorMatrixShop_desc1"),nil,getlocal("armorMatrixShop_desc2",{armorCfg.shopCD/86400})
	elseif shopType == "bestMixer" then -- 海兵方阵商店
		return FormatNumber(bestMixerVoApi:getMyMixCoin()),getlocal("bestMixer_shop_desc1"),nil,getlocal("bestMixer_shop_desc2")
	elseif shopType == "champion" then
		return {championshipWarVoApi:getMyPoint(),championshipWarVoApi:getMyCoin()},getlocal("mergeShop_champion_myGrade",{championshipWarVoApi:getGrade()})
	else
		return ""
	end
end

function allShopVoApi:changeSubTabNeedLb(shopType,subTabUseIdx)
	if shopType == "army" then
		if subTabUseIdx == 2 then
			local timeStrTb={}
			require "luascript/script/config/gameconfig/allianceShopCfg"
			for k,v in pairs(allianceShopCfg.aShopRefreshTime) do
				local str
				if(v[1]<10)then
					str="0"..v[1]
				else
					str=v[1]
				end
				str=str..":"
				if(v[2]<10)then
					str=str.."0"..v[2]
				else
					str=str..v[2]
				end
				table.insert(timeStrTb,str)
			end
			local timeStr=table.concat(timeStrTb, ", ")
			return getlocal("allianceShop_tip2",{timeStr})
		end

	end
end

function allShopVoApi:goToNewDia(selectShopType,curSubTab,selectIndex,layerNum)
	print("selectShopType===goToNewDia=====>>>>>",selectShopType,curSubTab,selectIndex)
	
	if selectShopType == "gems" or (selectShopType == "alien" and selectIndex == 1) then
		self:removeSelfAllDia()
		G_closeAllCommonDialog()
		vipVoApi:showRechargeDialog(layerNum)
	elseif selectShopType == "tender" then--超时空补给舰 
		tenderVoApi:showGetExpSmallDialog(layerNum)
	else
		local needTb = {}
		if selectShopType == "army" then
			local subTitleTb = {getlocal("gotoContributionSub_1"),getlocal("gotoContributionSub_2")}
			local titleStr = getlocal("getContribution")
			if curSubTab and curSubTab == 3 then--海域商店使用“公海币”需要修改
			    titleStr = getlocal("getADomainMoney")
                subTitleTb = {getlocal("getADomainMoneySub_1")}
			end
			needTb = {selectShopType=selectShopType , titleStr=titleStr , subTitleTb=subTitleTb,subTab=curSubTab}
			
		elseif selectShopType == "drill" then
			local subTitleTb = {getlocal("gotoMilitaryExercises")}
			needTb = {selectShopType=selectShopType , titleStr=getlocal("getMedal") , subTitleTb=subTitleTb}
			
		elseif selectShopType == "expe" then--远征积分
			local subTitleTb = {getlocal("gotoExpedition")}
			needTb = {selectShopType=selectShopType , titleStr=getlocal("mergeShop_getPoint") , subTitleTb=subTitleTb}
			
		elseif selectShopType == "diff" then--异元
			local subTitleTb = {getlocal("gotoDiffBattle")}
			needTb = {selectShopType=selectShopType , titleStr=getlocal("mergeShop_getPoint2") , subTitleTb=subTitleTb}
		elseif selectShopType == "seiko" then--精工
			local subTitleTb = {getlocal("gotoEquipForReesearch")}
			needTb = {selectShopType=selectShopType , titleStr=getlocal("getPieces") , subTitleTb=subTitleTb}
		elseif selectShopType == "feat" then--军功，
			local subTitleTb = {getlocal("gotoFighting")}
			needTb = {selectShopType=selectShopType , titleStr=getlocal("getCoins") , subTitleTb=subTitleTb}
		elseif selectShopType == "race" then--夺海奇兵
			local subTitleTb = {getlocal("gotoKillRace")}
			needTb = {selectShopType=selectShopType , titleStr=getlocal("getKillRace_coin") , subTitleTb=subTitleTb}
		elseif selectShopType == "alien" and selectIndex > 1 then--异星商店
			local subTitleTb = {getlocal("mergeShop_gotoGetAlienRes")}
			needTb = {selectShopType=selectShopType , titleStr=getlocal("mergeShop_getAlienRes"..(selectIndex-1)) , subTitleTb=subTitleTb}
		elseif selectShopType == "stone" then--异星宝石
			local subTitleTb = {getlocal("gotoRecuit"),getlocal("gotoWareHouseForLayOff")}
			needTb = {selectShopType=selectShopType , titleStr=getlocal("getExperience") , subTitleTb=subTitleTb}
		elseif selectShopType == "accessory" then--配件
			local subTitleTb = {getlocal("mergeShop_gotoAccessoryBag")}
			needTb = {selectShopType=selectShopType , titleStr=getlocal("mergeShop_getAccessorySmelt") , subTitleTb=subTitleTb}
			-- local subTitleTb = {getlocal("tender_shop_goto_desc")}
			-- needTb = {selectShopType=selectShopType , titleStr=getlocal("getExperience") , subTitleTb=subTitleTb}
		elseif selectShopType == "bestMixer" then -- 代币商店（极品融合器）
			needTb = {selectShopType=selectShopType , titleStr=getlocal("bestMixer_shop_coin_get") , subTitleTb={getlocal("bestMixer_shop_coin_desc")}}
		elseif selectShopType == "champion" then
			needTb = {selectShopType=selectShopType, titleStr=getlocal("mergeShop_champion_getPoint"), subTitleTb={getlocal("mergeShop_champion_gotoChampion")}}
			if selectIndex == 2 then
				needTb.titleStr = getlocal("mergeShop_champion_getCoin")
			end
		end
		require "luascript/script/game/scene/gamedialog/allShopSmalDiaChooseUsed"
		local bigAwardDia = allShopSmalDiaChooseUsed:new(layerNum+1,needTb)
        bigAwardDia:init()
	end
end

function allShopVoApi:getShopShowNameTb( )

	 return self.shopShowNameTb
end

function allShopVoApi:removeSelfAllDia()
	if self.allPropDialog then
		self.allPropDialog:close()
		self.allPropDialog = nil
	end
end

function allShopVoApi:getCursubLbStrTb(selectShop)

	if SizeOfTable(self.subLbTb) == 0 then
		self.subLbTb = {
			gems={getlocal("resource"),getlocal("help4_t3"),getlocal("chestText"),getlocal("otherText")},
			army={getlocal("allianceShop_tab1"),getlocal("allianceShop_tab2")},
			-- drill={getlocal("allianceShop_tab1")},--空table 表示 就1个商品表，非多签
			-- expe={getlocal("allianceShop_tab1")},
			diff={getlocal("acMayDay_tab2_title"),getlocal("serverwar_shop_tab3")},
			-- seiko={getlocal("allianceShop_tab1")},
			feat={getlocal("normal"),getlocal("allianceShop_tab2")},
			race={getlocal("killRace_grade_1"),getlocal("killRace_grade_2"),getlocal("killRace_grade_3"),getlocal("killRace_grade_4"),getlocal("killRace_grade_5")},
			-- alien={getlocal("allianceShop_tab1")},
			-- stone={getlocal("allianceShop_tab1")},
			accessory={"accessoryP8_1.png","accessoryP9_1.png","accessoryP10_1.png"},
			champion={getlocal("alliance_war_personal"),getlocal("mergeShop_champion_sub2",{1}),getlocal("mergeShop_champion_sub2",{2}),getlocal("mergeShop_champion_sub2",{3}),getlocal("mergeShop_champion_sub2",{4})}
		}
	    if base.allianceDomainSwitch==1 then
	    	table.insert(self.subLbTb["army"],getlocal("allianceDomain_shop"))
	    end
	end

	return self.subLbTb[selectShop] or {}
end

function allShopVoApi:getCurShopItem(selectShop,subTab,realTimeCallBack)
	
	if selectShop == "gems" then
		local gShopUseNum = {2,1,3,4}
		local shopItem = shopVoApi:getShopItemTb()[gShopUseNum[subTab]]-- shopVoApi:getShopItemByType(gShopUseNum[subTab])
		return shopItem or nil
	elseif selectShop == "army" then
		if subTab == 1 then
			return self.alliancePShopData or nil
		elseif subTab == 2 then
			return self.allianceAShopData or nil
		elseif subTab == 3 then
			return self.allianceDShopData or nil
		end
	elseif selectShop == "drill" then
		local shamBattlePropItem = arenaVoApi:getShop() or nil		
		return shamBattlePropItem
	elseif selectShop == "expe" then
		local expeditionItem = expeditionVoApi:getShop() or nil
		return expeditionItem
	elseif selectShop == "diff" then
		if subTab == 1 then
			return dimensionalWarVoApi:getShopList() or nil
		else
			return dimensionalWarVoApi:getPointDetail() or nil
		end
	elseif selectShop == "seiko" then
		return heroEquipAwakeShopCfg.pShopItems or nil
	elseif selectShop == "feat" then
		return self.featData or nil
	elseif selectShop == "race" then
		if self.raceData and self.raceData[subTab] then
			return self.raceData[subTab]
		end
		return nil
	elseif selectShop == "alien" then
		return alienTechVoApi:getAlienShopData() or nil
	elseif selectShop == "stone" then
		return alienStoneCfg.shopList
	elseif selectShop == "accessory" then
		if self.accessoryData and self.accessoryData[subTab] then
			return self.accessoryData[subTab]
		end
		return nil
	elseif selectShop == "superequip" then
		return superEquipVoApi:getShopListForShow()
	elseif selectShop == "tender" then
		return tenderCfg.shopList
	elseif selectShop == "armorMatrix" then
		return armorCfg.matrixShop
	elseif selectShop == "bestMixer" then
		return bestMixerCfg.shopList
	elseif selectShop == "champion" then
		local warCfg = championshipWarVoApi:getWarCfg()
		local shopTb
		if subTab == 1 then
			shopTb = warCfg.pointShop
		else
			shopTb = warCfg["championWarShop"..(subTab-1)]
		end
		if shopTb then
		    local shopList = {}
		    for k = 1, SizeOfTable(shopTb) do
		        local id
		        if subTab == 1 then
		        	id = "p"..k
		        else
		        	id = "c"..k
		        end
		        local shopItem = shopTb[id]
		        local reward = FormatItem(shopItem.r)[1]
		        table.insert(shopList, {id = id, bn = shopItem.bn, p = shopItem.p, r = reward, nfr = shopItem.r})
		    end
		    return shopList
		end
	end
end


function allShopVoApi:SocketNewData(selectShop,subTab,realTimeCallBack,isSpeical,isNeedRef)
	-- print("~~~~~~~~~SocketNewData: ", selectShop,subTab,isNeedRef)
	if selectShop == "army" then
		if subTab == 1 then
			local function getDataCallback(data)
				self.alliancePShopData={}
				require "luascript/script/config/gameconfig/allianceShopCfg"
				for k,v in pairs(allianceShopCfg.pShopItems) do
					local cellData={}
					cellData.id=v.id
					cellData.rewardTb=FormatItem(v.reward)
					cellData.lv=v.lv
					cellData.price=v.price
					cellData.maxTime=v.pBuyNum
					if(data[v.id])then
						cellData.curTime=data[v.id]
					else
						cellData.curTime=0
					end
					local length=#self.alliancePShopData
					local flag=false
					for i=1,length do
						if(cellData.lv<self.alliancePShopData[i].lv)then
							flag=true
							table.insert(self.alliancePShopData,i,cellData)
							break
						elseif(cellData.lv==self.alliancePShopData[i].lv)then
							local id1=tonumber(string.sub(cellData.id,2))
							local id2=tonumber(string.sub(self.alliancePShopData[i].id,2))
							if(id1<id2)then
								flag=true
								table.insert(self.alliancePShopData,i,cellData)
								break
							end
						end
					end
					if(flag==false)then
						table.insert(self.alliancePShopData,cellData)
					end
				end
				if realTimeCallBack then
					realTimeCallBack(selectShop,subTab)
				end
			end
			allianceShopVoApi:getPShopData(getDataCallback)
		elseif subTab == 2 then
			local function getADataCallback(data)
				self.allianceAShopData={}
				require "luascript/script/config/gameconfig/allianceShopCfg"
				for k,v in pairs(data) do
					local cellData={}
					local cfg=allianceShopCfg.aShopItems[v.id]
					cellData.id=v.id
					cellData.rewardTb=FormatItem(cfg.reward)
					cellData.price=cfg.price
					cellData.maxTime=cfg.aBuyNum
					cellData.maxPTime=cfg.pBuyNum
					cellData.curTime=v.aNum
					cellData.userBuy=v.pNum
					cellData.index=v.index
					table.insert(self.allianceAShopData,cellData)
				end	
				if realTimeCallBack then
					realTimeCallBack(selectShop,subTab)
				end
			end
			if isNeedRef then
				allianceShopVoApi:getAShopData(getADataCallback)
			else
				if realTimeCallBack then
					realTimeCallBack(selectShop,subTab)
				end
			end
		elseif subTab == 3 then
			local function getDDataCallback(data)
				self.allianceDShopData = {}	
			    require "luascript/script/config/gameconfig/allianceShopCfg"
				for k,v in pairs(allianceShopCfg.sShopItems) do
					local cellData={}
					cellData.id=v.id
					cellData.rewardTb=FormatItem(v.reward)
					cellData.lv=v.lv
					cellData.maxTime=v.pBuyNum
					if(data[v.id])then
						cellData.curTime=data[v.id]
					else
						cellData.curTime=0
					end
					--海域商店公海币消耗降低x%（消耗类）
					local buffNum=G_addBuff("b29") or 0
					cellData.price=math.ceil(v.price*(1-buffNum))
					table.insert(self.allianceDShopData,cellData)
				end

				local function sortFunc(a,b)
					if a.lv == b.lv then
			            local id1=tonumber(string.sub(a.id,2))
						local id2=tonumber(string.sub(b.id,2))
						return id1<id2
					end
					return a.lv<b.lv
				end
				table.sort(self.allianceDShopData,sortFunc)

				if realTimeCallBack then
					realTimeCallBack(selectShop,subTab)
				end
			end
			local function getDData()
	            allianceShopVoApi:getDShopData(getDDataCallback)
	        end

            if isNeedRef then
            	allianceDomainVoApi:initMemberData(getDData)
            else
            	getDData()
            end
		end
	elseif selectShop == "drill" then
		-- print("isNeedRef~=====>>>>",isNeedRef)
		if isNeedRef == nil then
			if realTimeCallBack then
	            realTimeCallBack(selectShop,subTab)
	        end
	    else
	    	local function callback(fn,data)
		        local ret,sData=base:checkServerData(data)
		        if ret==true then
					local function reCallback(fn,data2)
				        local ret2,sData2=base:checkServerData(data2)
				        if ret2==true then
				        	if realTimeCallBack then
					            realTimeCallBack(selectShop,subTab)
					        end
				        end
				    end
				    socketHelper:shamBattleGetshop(reCallback)
			    end
			end
	    	socketHelper:militaryGet(callback)
	    end
	elseif selectShop == "expe" then
		local function callback(fn,data)
	    	local ret,sData=base:checkServerData(data)
	    	if ret == true then
				local function reCallback(fn,data2)
		            local ret2,sData2=base:checkServerData(data2)
		            if ret2==true then
		            	if realTimeCallBack then
				            realTimeCallBack(selectShop,subTab)
				        end
		            end
		        end
		        socketHelper:expeditionGetshop(reCallback)
		    end
		end
		-- print("isNeedRef~=====in expe~~~~>>>>",isNeedRef)
		if isNeedRef == nil then
			if realTimeCallBack then
	            realTimeCallBack(selectShop,subTab)
	        end
		else
			socketHelper:expeditionGet(callback)
		end
    elseif selectShop == "diff" then
        if isNeedRef == nil then
	    	if realTimeCallBack then
	            realTimeCallBack(selectShop,subTab)
	        end
	    else
	    	local function shopInfoCall()
	    		local function reCallback(fn,data)
	    			dimensionalWarVoApi:setPointDetailFlag(1)
	            	if realTimeCallBack then
			            realTimeCallBack(selectShop,subTab)
			        end
		        end
		        dimensionalWarVoApi:formatPointDetail(reCallback)
		    end
	    	dimensionalWarVoApi:getShopInfo(shopInfoCall)
	    end
    elseif selectShop == "feat" then
    	-- selectShop = selectShop == nil and 1 or selectShop
    	local function callback()
			self.featData={}
			local useData = subTab == 1 and rpShopVoApi:getSbItemList() or rpShopVoApi:getNbItemList()
			if(useData==nil)then
				return realTimeCallBack(selectShop,subTab)
			end
			local length=#useData
			for i=1,length do
				local vo=useData[i]
				local cellData={}
				cellData.id=vo.id
				cellData.rewardTb=FormatItem(vo.cfg.reward)
				cellData.rank=vo.cfg.rank
				cellData.price=vo.cfg.price
				cellData.maxTime=vo.cfg.buynum
				cellData.curTime=vo.buyNum
				cellData.gemprice=vo.cfg.gemprice
				table.insert(self.featData,cellData)
			end
			if realTimeCallBack then
	            realTimeCallBack(selectShop,subTab)
	        end
		end
		-- self:checkShopOpen()
		if isSpeical then
			callback()
		else
	    	rpShopVoApi:refresh(callback)
	    end
	elseif selectShop == "race" then
		if isNeedRef == nil then
            if realTimeCallBack then
	            realTimeCallBack(selectShop,subTab)
	        end
		else
			-- 数据初始化
			local function requestCallBack(giveTb)
				-- 重置需要判断段位是否下降
				killRaceVoApi:setCheckGradeLessFlag(false)
				if self.raceData==nil then
					-- 初始化全部商品
					self.raceData = {}
					-- 遍历商店配置
					for k,v in pairs(killRaceCfgVer.raceShop) do
						self.raceData[k] = {}
						local length = SizeOfTable(v)
						-- 找商品
						for idx=1,length,1 do
							local cfg = v["i"..idx]
							if cfg then
								local vo = {}
								vo.key = "i"..idx
								vo.queue = cfg[1]
								vo.price = cfg[2]
								vo.num = cfg[3]
								vo.reward = FormatItem(cfg[4])
								if vo.reward and vo.reward[1] then
									vo.reward = vo.reward[1]
								end
								table.insert(self.raceData[k],vo)
							end
						end
					end
				end
				if realTimeCallBack then
		            realTimeCallBack(selectShop,subTab)
		        end
		    end
		    -- 打开夺海奇兵面板，重新初始化数据，需要判断段位是否下降
		    killRaceVoApi:setCheckGradeLessFlag(true)
		    killRaceVoApi:requestInitData(requestCallBack)
        end
	elseif selectShop == "alien" then
		if isNeedRef == nil then
            if realTimeCallBack then
	            realTimeCallBack(selectShop,subTab)
	        end
		else
		    local function refreshFunc(fn,data)
		        if realTimeCallBack then
		            realTimeCallBack(selectShop,subTab)
		        end
		    end
		    alienTechVoApi:requestAlienShopData(1,refreshFunc)
		end
	elseif selectShop == "stone" then
		if isNeedRef == nil then
			if realTimeCallBack then
	            realTimeCallBack(selectShop,subTab)
	        end
		else
	        local function requestCallBack()
				if realTimeCallBack then
		            realTimeCallBack(selectShop,subTab)
		        end
			end
			local function initCallBack()
				alienWeaponStoneVoApi:initShopData(requestCallBack)
			end
			alienWeaponStoneVoApi:requestInit(initCallBack)
		end
	elseif selectShop == "accessory" then
		local function initDataFunc()
			if self.accessoryData == nil then
				self.accessoryData={}
			    for i=1,3 do
			        self.accessoryData[i]={}
			    end
			    local shopCfg=accessoryCfg.shopItems
			    for k,v in pairs(shopCfg) do
			        if(v.type==4)then
			            if(self.accessoryData[1])then
			                table.insert(self.accessoryData[1],v)
			            end
			        elseif(v.type==6)then
			            if(self.accessoryData[2])then
			                table.insert(self.accessoryData[2],v)
			            end
			        else
			            if(self.accessoryData[3])then
			                table.insert(self.accessoryData[3],v)
			            end
			        end
			    end

			    for i=1,3 do
			        local function sortFunc(a,b)
			            return a.index<b.index
			        end
			        table.sort(self.accessoryData[i],sortFunc)
			    end
			end
			if realTimeCallBack then
	            realTimeCallBack(selectShop,subTab)
	        end
		end

	    if accessoryVoApi.dataNeedRefresh==true then
            local function onRequestEnd(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    if sData and sData.data and sData.data.accessory then
                        accessoryVoApi:onRefreshData(sData.data.accessory)
                        initDataFunc()
                    end
                end
            end
            socketHelper:getAllAccesory(onRequestEnd)
        else
            initDataFunc()
        end
    elseif selectShop == "tender" then
    	local function tenderCallBack()
    		if realTimeCallBack then
	            realTimeCallBack(selectShop,subTab)
	        end
    	end
    	tenderVoApi:refreshData(tenderCallBack)
    elseif selectShop == "armorMatrix" then
    	local function armorCallBack()
    		if realTimeCallBack then
	            realTimeCallBack(selectShop,subTab)
	        end
    	end
    	armorMatrixVoApi:armorGetData(armorCallBack)
    elseif selectShop == "bestMixer" then
    	local function bestMixerCallBack()
    		if realTimeCallBack then
	            realTimeCallBack(selectShop,subTab)
	        end
    	end
    	bestMixerVoApi:initData(bestMixerCallBack)
    elseif selectShop == "champion" then
    	local function championCallBack()
    		if realTimeCallBack then
	            realTimeCallBack(selectShop,subTab)
	        end
    	end
    	championshipWarVoApi:championshipWarGet(championCallBack, false)
	elseif realTimeCallBack then
		realTimeCallBack(selectShop,subTab)
	end
end


function allShopVoApi:everyShopVoApiSpeicalUse(shopType)
	
	if shopType == "feat" then
		if rpShopVoApi then
			rpShopVoApi:refreshSelfRecentOpenTime()
		end
	end
end

function allShopVoApi:isCanGo(selectKey,useNum)--商店跳转功能 等级限制提示
    local curLv = playerVoApi:getPlayerLevel()--needRoleLevel
    local NeedTipLv = 0
    if selectKey == "army" then
    	local isHasAlliance = allianceVoApi:isHasAlliance()--是否加入军团
    	local isHasBuilding = true
        local buildVo=buildingVoApi:getBuildiingVoByBId(1)
        if buildVo and buildVo.level<5 then --指挥中心5级开放军团
        	isHasBuilding = false
        end
        return isHasAlliance,isHasBuilding
    elseif selectKey == "drill" and curLv < 10 then
        NeedTipLv = 10
    elseif selectKey == "expe" then
    	local expeditionOpenLv=base.expeditionOpenLv or 25
    	if curLv < expeditionOpenLv then
	        NeedTipLv = expeditionOpenLv
	    end
    elseif selectKey == "diff" and curLv < 30 then
        NeedTipLv = 30
    elseif selectKey == "seiko" and curLv < 30 then
        NeedTipLv = 30
    elseif selectKey == "feat" and rpShopVoApi:checkShopOpen() == false then -- 军功不到开放时间
        return false
    elseif selectKey == "race" then
    	local raceNeedLv = killRaceVoApi:getPermitLevel()
    	-- 等级不足
        if raceNeedLv > 0 and curLv< raceNeedLv then
        	NeedTipLv = raceNeedLv
            return false,NeedTipLv
        end
        -- 状态，数据维护倒计时
        local status,cdTime = killRaceVoApi:getSeasonStatus()
        -- 数据维护期,不能进入
        if status==0 or status==3 then
        	return false,-1
        end
    elseif selectKey == "alien" then
    	local alienNeedlv = alienShopCfg.shopOpenLevel
    	if alienNeedlv > 0 and curLv < alienNeedlv then
    		NeedTipLv = alienNeedlv
    	end
    elseif selectKey == "stone" then
    	local stoneNeedLv = alienStoneCfg.others.unlocklevel
    	if curLv < stoneNeedLv then
    		NeedTipLv = stoneNeedLv
    	end
    elseif selectKey == "accessory" and curLv < 8 then
        NeedTipLv = 8
    elseif selectKey == "tender" and curLv<tenderVoApi:getPermitLevel() then
    	NeedTipLv = tenderVoApi:getPermitLevel()
    elseif selectKey == "armorMatrix" and curLv < armorMatrixVoApi:getPermitLevel() then
    	NeedTipLv = armorMatrixVoApi:getPermitLevel()
    elseif selectKey == "bestMixer" then
    	if curLv < bestMixerVoApi:getPermitLevel() then
	    	NeedTipLv = bestMixerVoApi:getPermitLevel()
	    else
	    	if allianceVoApi:isHasAlliance()==false then
	    		return false,-1
	    	end
	    end
	elseif selectKey == "champion" then
		if curLv < championshipWarVoApi:getOpenLevel() then
			NeedTipLv = championshipWarVoApi:getOpenLevel()
		else
			if allianceVoApi:isHasAlliance()==false then
	    		return false,-1
	    	end
	    	local state = championshipWarVoApi:getWarState()
		    if state == 40 or state < 10 then --休息期
		        return false,-2
		    end
	    end
    end

    if NeedTipLv > 0 then
        return false,NeedTipLv
    end
    return true
end
function allShopVoApi:showTipDia(selectShop,curSubTab,layerNum )
	local tabStr,titleStr,textSize={},getlocal("dialog_title_prompt"),G_getCurChoseLanguage() =="ru" and 22 or 25
	local textColorTab = {}
	if selectShop == "army" then
		titleStr = getlocal("activity_baseLeveling_ruleTitle")
		require "luascript/script/config/gameconfig/allianceShopCfg"
		if curSubTab == 1 then
			for i=1,2 do
		        table.insert(tabStr,getlocal("allianceShop_info_p"..i,{allianceShopCfg.cdTime/3600}))
		    end
		elseif curSubTab == 2 then
			table.insert(tabStr,getlocal("allianceShop_info_a1",{allianceShopCfg.cdTime/3600}))
			table.insert(tabStr,getlocal("allianceShop_info_p2"))
		elseif curSubTab == 3 then
			tabStr={getlocal("allianceDomain_shop_info_2"),getlocal("allianceDomain_shop_info_3"),getlocal("allianceDomain_shop_info_4")}
		end
			
	elseif selectShop == "diff" then
		textColorTab = {nil,nil,G_weakWarningColor}
		for i=1,3 do
	        table.insert(tabStr,getlocal("dimensionalWar_point_shop_desc"..i))
	    end
	elseif selectShop == "feat" then
		-- textColorTab = {G_ColorYellow,G_ColorYellow,G_ColorYellow,G_ColorYellow,G_ColorYellow}
		for i=1,5 do
	        table.insert(tabStr,getlocal("rpshop_info"..i))
	    end
    elseif selectShop == "stone" then
	    tabStr = {getlocal("aw_stone_shop_info_1"),getlocal("aw_stone_shop_info_2"),getlocal("aw_stone_shop_info_3")}
	elseif selectShop == "superequip" then
		tabStr = {getlocal("superEquip_shop_info_1"),getlocal("superEquip_shop_info_2"),getlocal("superEquip_shop_info_3")}
	elseif selectShop == "champion" then
		tabStr = {getlocal("championshipWar_shop_tip1"),getlocal("mergeShop_champion_tip2"),getlocal("championshipWar_shop_tip3")}
	end
    tipShowSmallDialog:showStrInfo(layerNum+1,true,true,nil,titleStr,tabStr,textColorTab,textSize)
end
