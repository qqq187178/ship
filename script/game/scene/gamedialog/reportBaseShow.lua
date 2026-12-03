reportBaseShow={}-- 战报详情面板
function reportBaseShow:new(layerNum,chatSender,showType,report,detailDialog)
    local nc={
            layerNum = layerNum,
            chatSender = chatSender,
            totalWidth = G_VisibleSizeWidth - 30,
            titleHeight = 50,
            btnSpace = 50,--变强按钮所占高度
		    qiangduSpace = 80,--强度所占高度(上下预留10像素，强度文字中间间隔10)
		    iconSize = 90, --所有图标的大小
		    fleetIconHeight = 120, -- 战舰图标一行高度
		    iconSpace = 20, --所有图标的间隔
		    detailShowFlag = nil,
		    showType = showType,--showType 1 邮件战报 2 军演  3 远征军  4 异星武器掠夺  5 异星武器护航 6军团锦标赛军团战 8资源战
		    report = report,
		    detailDialog = detailDialog,
		    isAttacker=nil,
            showList=nil,
		    tv = nil,

		    equipCellHeight = nil, -- 超级装备的高度
          }
    setmetatable(nc,self)
    self.__index=self
    return nc
end

function reportBaseShow:initData()
	if self.showType == 1 then
        self.isAttacker = emailVoApi:isAttacker(self.report,self.chatSender)
	else
		if self.report.type==1 then
			self.isAttacker=true
		else
			self.isAttacker=false
		end
	end

	self.showList = {}
	if base.tenderSwitch==1 then
		table.insert(self.showList,"tender")
	end
	if base.plane==1 and self.report.plane then
		table.insert(self.showList,"plane")
	end
	if base.plane==1 and base.plane2 == 1 and self.report.report and self.report.report.d and self.report.report.d.guozai then
		table.insert(self.showList,"planeOl")
	end
	if base.heroSwitch==1 and self.report.hero then
		table.insert(self.showList,"hero")
	end
	if base.ifAccessoryOpen==1 and self.report.accessory then
		table.insert(self.showList,"accessory")
	end
	if self.showType ~= 3 then
		if base.armor == 1 and self.report.armor then
			table.insert(self.showList,"armorMatrix")
		end
	end
	if base.superEquipSwitch==1 and self.report.superEquip ~= nil then
		table.insert(self.showList,"superEquip")
	end
	if self.showType ~= 3 then
		if base.alienWeaponSwitch == 1 and self.report.alienWeapon then
	        table.insert(self.showList,"alienWeapon")
		end
	end
	if base.medalSwitch == 1 and self.report.badge then
       table.insert(self.showList,"medal")
	end

	if base.alienArmsSwitch == 1 and self.report.report and self.report.report.d and self.report.report.d.aastren then
       table.insert(self.showList,"alienArms")
	end

	if base.tacticalSwitch == 1 and self.report.report and self.report.report.d and self.report.report.d.com then
		table.insert(self.showList,"tactical")
	end

	if base.zjtz == 1 and self.report.report and self.report.report.d and self.report.report.d.fdq then
		table.insert(self.showList,"zjtz")
	end

	if base.warDirectorSwitch == 1 and self.report.report and self.report.report.d and self.report.report.d.wdir then
		table.insert(self.showList,"warDirector")
	end

	if base.AITroopsSwitch == 1 and self.report then
		if self.report.aitroops==nil and self.report.report and self.report.report.d.aireport then
	        self.report.aitroops=G_clone(self.report.report.d.aireport)
	        if #self.report.aitroops[1]<1 then
	        	self.report.aitroops[1]={0,0,0,0,0,0}
	        end
	        if #self.report.aitroops[2]<1 then
	        	self.report.aitroops[2]={0,0,0,0,0,0}
	        end
	        for k,v in pairs(self.report.aitroops) do
	        	for m,n in pairs(v) do
	        		if tostring(n)~="0" then
						local tb=Split(n,"-")
						self.report.aitroops[k][m]=tb[1].."-"..tb[2].."-0-"..tb[3].."-0-"..tb[4]
					end
	        	end
	        end
	    end
		if self.report.aitroops then
			table.insert(self.showList,"aitroops")
		end
	end

	if base.eliteShipSwitch == 1 and self.report.report and self.report.report.d and self.report.report.d.eliteShip then
		table.insert(self.showList,"eliteShip")
	end

	if base.domainTechSwitch == 1 then
		table.insert(self.showList,"domainTech")
		spriteController:addPlist("public/domainTech/domainTechImage.plist")
		spriteController:addTexture("public/domainTech/domainTechImage.pvr.ccz")
	end

	if base.reactorSwitch == 1 then -- 配件反应堆
		table.insert(self.showList,"reactor")
	end

	if warAirShipVoApi:checkSysOpen() == true and self.report.report and self.report.report.d.asinfo  then
		table.insert(self.showList,"airship")
	end

	if mechaVoApi:checkOpen() == true and self.report.report and self.report.report.d.mechainfo  then
		self.addMechaPlist = true
		G_ap("public/mecha/fight/mechaImage_report")
		table.insert(self.showList,"mecha")
	end

	if self.report and self.report.islandType and (self.report.islandType == G_landType_acYlc_t1 or self.report.islandType == G_landType_acYlc_t3) then
		self.addYlcPlist = true
		G_ap("public/acYlc/acYlc")
	end

	if dockRefitVoApi:checkSwitch() == true and self.report.report and self.report.report.d.dock  then
		self.addDockRefitPlist = true
		G_ap("public/dockRefit/dockRefitImage1")
		G_ap("public/dockRefit/dockRefitImage2")
		table.insert(self.showList,"dockRefit")
	end

	if shipFormationVoApi:isOpen2() == true and self.report.report and self.report.report.d.sftinfo  then
		self.addShipFormationPlist = true
		G_ap("public/shipFormation/shipFormation_report")
		table.insert(self.showList,"shipFormation")
	end

	-- 深海秘宝
	if spyVoApi:isOpen() == true and self.report.report and self.report.report.d.spyreport  then
		self.addSpyPlist = true
		G_ap("public/spy/spyRoleImage")
		G_ap("public/spy/spyInfostationImage")
		table.insert(self.showList,"spy")
	end

	-- 战地孤岛
	if warLandVoApi:checkOpen() == true and self.report.warLandBoom then
		table.insert(self.showList,"warLand")
	end

	if self.report.dmginfo then
		self.report.dmginfo[3] = G_clone(self.report.dmginfo[1])
		self.report.dmginfo[4] = G_clone(self.report.dmginfo[1])
		self.report.dmginfo[5] = G_clone(self.report.dmginfo[1])
	end

end


function reportBaseShow:setTv(tv)
	self.tv = tv
end

function reportBaseShow:setDetailShowFlag(flag)
	self.detailShowFlag = flag
end

--tv 显示项数量
function reportBaseShow:getShowCellNum()
	if self.report==nil or SizeOfTable(self.report)==0 then
		do 
		    return 0
	    end
	end

	local cellNum = 4 --基础4个（双方信息以及战斗结果+奖励结算+战损对比+养成对比）
	if self.detailShowFlag == true then
		return cellNum + SizeOfTable(self.showList)
	end
	return cellNum
end

--~~~~~~~~~~~~~~~~~~~TV各项高度 start~~~~~~~~~~~~~~~~~~~~~~~~~~~
function reportBaseShow:getReportInfo1Height()
	if self.report and self.report.islandType==8 then
		return  250 + 200--250上 200 下
	end
	return 150 + 200--150上 200 下
end

function reportBaseShow:getReportInfo2BaseHeight()
	return self.titleHeight + 50 * 2
end

-- 战损展示cell的高度
function reportBaseShow:getReportInfo3Height()
	local shipLossStr
	if self.showType then
		if self.showType == 1 then
			if self.report and self.report.islandType then
				local islandType = self.report.islandType
				if islandType and islandType ==7 then--海盗
					shipLossStr = getlocal("report_shipLossDes2")
				elseif islandType and islandType == 9 then -- 海域战争
					shipLossStr = getlocal("report_shipLossDes5")
				elseif islandType and islandType == 10 then -- 联合军演
					shipLossStr = getlocal("unionDrill_repairText")
				elseif islandType and islandType == 100 then--入侵军
				elseif islandType and islandType == G_landType_omegaTeam then -- 欧米伽小队
					shipLossStr = getlocal("report_shipLossDes4")
				elseif islandType and islandType == 101 then -- 异星怪兽
					shipLossStr = getlocal("report_shipLossAlienMonster",{alienMonsterVoApi:getConfig()["battleDamage"]*100})
				elseif infoStationCfg and islandType and (islandType == G_landType_infoStation_t1 or islandType == G_landType_infoStation_t2 or islandType == G_landType_infoStation_t3 or islandType == G_landType_infoStation_t4) then
					shipLossStr = getlocal("report_shipLossDes6",{infoStationCfg.injuryRateP*100, infoStationCfg.deadRateP*100})
				else--城市战/矿点战/将领试炼
					--这里只是计算高度，所以不用计算实际值
	                shipLossStr = getlocal("report_shipLossDes1",{"80%","20%"})
				end
			end
		elseif self.showType == 2 or self.showType == 4 or self.showType == 5 or self.showType==8 then--军演/异星武器掠夺/异星武器护航
            shipLossStr = getlocal("report_shipLossDes4")
        elseif self.showType == 3 then--远征
        	shipLossStr = getlocal("report_shipLossDes3")
		end
	end
	local shipLossAddH = 0
	if shipLossStr then
	    local shipLossLb=GetTTFLabelWrap(shipLossStr,G_t15,CCSizeMake(G_VisibleSizeWidth - 30,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        shipLossAddH = shipLossLb:getContentSize().height + 40
    end

    -- 军团集结队友的战损信息展示需要的高度
    if self.report.dmginfo and self.report.gatherDamageId then
    	self.armyGatherDmgHeight = 70
    end

	return self.titleHeight + 3 * (self.fleetIconHeight + 20) + 20 + shipLossAddH + (self.armyGatherDmgHeight or 0) -- 3行，每行图标大小 120 数量空隙 20,100底部修理信息展示高度
end
function reportBaseShow:getReportInfo4Height()
	return self.titleHeight + 20 + 80 * SizeOfTable(self.showList) + 60 + self.btnSpace
end

function reportBaseShow:getReportInfoHeroHeight(isAddBtn)
	local  height = self.titleHeight + 50 + 2 * (self.iconSize + self.iconSpace) + self.iconSize + self.qiangduSpace	--heroScoreTb[1]--我方将领强度   heroScoreTb[2]--敌方将领强度
	if isAddBtn == true then
		height = height + self.btnSpace
	end
	return height
end

function reportBaseShow:getReportInfoAccessoryHeight(isAddBtn)
    local height = self.titleHeight + 50 +  2 * 50 + self.qiangduSpace
    if accessoryVoApi:isUpgradeQualityRed()==true then
    	height = height + 50
    end
    if isAddBtn == true then
    	height = height + self.btnSpace
    end
    return height
end

function reportBaseShow:getReportInfoArmorHeight(isAddBtn)
	local maxRow = 2
	if armorMatrixVoApi:checkArmorShopOpen()==true then
		maxRow = 3
	end
    local height = self.titleHeight + 50 +  maxRow * 50 + self.qiangduSpace
    if isAddBtn == true then
    	height = height + self.btnSpace
    end
    return height
end

--获得超级装备的高度
function reportBaseShow:getReportInfoSEHeight(myEquip,enemyEquip)
    local myEquipStrong = 0--我方超级装备强度
	local enemyEquipStrong = 0--敌方超级装备强度
	local myH,enemyH = 0,0
	if myEquip then
		local myEquipArr = Split(myEquip,"-")
		local myEquipSkill
		if myEquipArr and SizeOfTable(myEquipArr) > 1 then
			local attUp,strong,posTb = superEquipVoApi:getAttAndStrongAndSkillForReport(myEquipArr)

            myEquipSkill = superEquipVoApi:getSEMasterSkillsByPosTb(posTb,myEquipArr)
            
		    myEquipStrong = strong
		    
		    myH = SizeOfTable(myEquipSkill) * 50
		else
		    local myEquipCfg = superEquipVoApi:getEquipCfgById(myEquip)
		    if myEquipCfg then
		        myEquipSkill = myEquipCfg.skill
		        myEquipStrong=myEquipCfg.qiangdu
		    end
		    myH = 50
		end
	end

	if enemyEquip then
		local enemyEquipArr = Split(enemyEquip,"-")
		local enemyEquipSkill
		if enemyEquipArr and SizeOfTable(enemyEquipArr) > 1 then
			local attUp,strong,posTb = superEquipVoApi:getAttAndStrongAndSkillForReport(enemyEquipArr)
            enemyEquipSkill = superEquipVoApi:getSEMasterSkillsByPosTb(posTb,enemyEquipArr)
		    
		    enemyEquipStrong = strong

		    enemyH = SizeOfTable(enemyEquipSkill) * 50
		else
		    local enemyEquipCfg = superEquipVoApi:getEquipCfgById(enemyEquip)
		    if enemyEquipCfg then
		        enemyEquipSkill = enemyEquipCfg.skill
		        enemyEquipStrong=enemyEquipCfg.qiangdu
		    end
		    enemyH = 50
	    end
	end

	if myEquipStrong < enemyEquipStrong then
        myH = myH + self.btnSpace
	end


    local height = self.titleHeight + 50 + 231 +  math.max(myH,enemyH)
	return height
end

function reportBaseShow:getReportInfoAlienWeaponHeight(isAddBtn)
	local heightDiff = 0
	if alienWeaponStoneVoApi:checkFuncOpen()==true then
		heightDiff = 20
	end
    local height = self.titleHeight + 10 + 3 * (self.iconSize + self.iconSpace + heightDiff) + self.qiangduSpace
    if isAddBtn == true then
    	height = height + self.btnSpace + G_getLS(0,20)
    end
    return height
end

function reportBaseShow:getReportInfoTenderHeight(isAddBtn)
	return 360
end

function reportBaseShow:getReportInfoWarDirectorHeight(isAddBtn)
	return 360
end

function reportBaseShow:getReportInfoAIHeight(isAddBtn)
	return 600
end

-- 邮件中飞机占的高度
function reportBaseShow:getPlaneReportHeight(isAddBtn)
	return 380
end

-- 精英战舰技能的高度
function reportBaseShow:getReportInfoEliteShipHeight(isAddBtn)
	return 600
end

-- 海域科技的高度
function reportBaseShow:getReportInfoDomainTechHeight(isAddBtn)
	return 610
end

-- 配件反应堆强度的高度
function reportBaseShow:getReportInfoReactorHeight(isAddBtn)
	return 220
end

-- 飞艇强度的高度
function reportBaseShow:getReportInfoAirShipHeight(isAddBtn)
	return 360
end

-- 机甲强度的高度
function reportBaseShow:getReportInfoMechaHeight(isAddBtn)
	return 360
end

-- 船坞改造武器的高度
function reportBaseShow:getReportInfoDockRefitHeight()
	return 380
end

function reportBaseShow:getReportInfoSpyHeight()
	local baseHeight = 300
	local rowHeight = 135 -- keep in sync with addReportSpy layout
	local maxCols = 4

	if not self.report then
		return baseHeight
	end

	local asData1, asData2 = reportVoApi:getSpyInfoData(self.report,self.isAttacker)
	local mySpyList = asData1 and asData1[2] or nil
	local enemySpyList = asData2 and asData2[2] or nil
	local myCount = mySpyList and SizeOfTable(mySpyList) or 0
	local enemyCount = enemySpyList and SizeOfTable(enemySpyList) or 0
	local maxCount = math.max(myCount, enemyCount)
	local rowCount = math.ceil(maxCount / maxCols)
	if rowCount < 1 then
		rowCount = 1
	end

	return baseHeight + (rowCount - 1) * rowHeight
end

function reportBaseShow:getReportInfoWarLandHeight()
	return 350
end

function reportBaseShow:getReportInfoPlaneOlHeight(isAddBtn)
	local heightDiff = 0
	if alienWeaponStoneVoApi:checkFuncOpen()==true then
		heightDiff = 20
	end
    local height = self.titleHeight + 10 + 4 * (self.iconSize + self.iconSpace + heightDiff) + self.qiangduSpace
    if isAddBtn == true then
    	height = height + self.btnSpace
    end
    return height
end

function reportBaseShow:getReportInfoMedalHeight(myMedal,enemyMedal)
	local  height = self.titleHeight + 50 + 2 * (self.iconSize + self.iconSpace) + self.iconSize + self.qiangduSpace
    local myStrong = 0--我方徽章强度
	local enemyStrong = 0--敌方徽章强度
	if myMedal then
		myStrong = medalVoApi:getMedalStrongByMedalTb(myMedal)
	end
	if enemyMedal then
		enemyStrong = medalVoApi:getMedalStrongByMedalTb(enemyMedal)
	end
    if myStrong < enemyStrong then
    	height = height + self.btnSpace
    end
    return height
end

function reportBaseShow:getReportInfoAlienArmsHeight(myMedal,enemyMedal)
	return 300
end
function reportBaseShow:getReportInfoTacticalHeight(myTactical,enemyTactical)
	local height = self.titleHeight + 50 + 2 * (120 + self.iconSpace) + G_getLS(120,150) + self.qiangduSpace
    local myStrong = 0--我方徽章强度
	local enemyStrong = 0--敌方徽章强度
	if myTactical then
		myStrong = tacticalVoApi:getStrongTotal(myTactical)
	end
	if enemyTactical then
		enemyStrong = tacticalVoApi:getStrongTotal(enemyTactical)
	end
    if myStrong < enemyStrong then
    	height = height + self.btnSpace
    end
    return height
end

function reportBaseShow:getCellHeightByIdx(idIndex)
	local cellHeight = 0
	if idIndex and idIndex > 0 then
		if idIndex == 1 then
            cellHeight = self:getReportInfo1Height()
		elseif idIndex == 2 and self.showType ~= 2 and self.showType ~= 3 and self.showType ~= 6 and self.showType~=G_FIGHT_TYPE_LLDJ then--军演和远征和锦标赛没有奖励
            cellHeight = self:getReportInfo2BaseHeight()
		elseif idIndex == 3 then
            cellHeight = self:getReportInfo3Height()
		elseif idIndex == 4 then
            cellHeight = self:getReportInfo4Height(SizeOfTable(self.showList))
		elseif idIndex > 4 then
			local classIndex = idIndex - 4
		    if classIndex <= SizeOfTable(self.showList) then
				local showClass = self.showList[classIndex]
			    if showClass == "plane" then
			    	local planeTb,planeScoreTb = reportVoApi:getReportPlaneData(self.report.plane,self.isAttacker)
                    cellHeight = self:getPlaneReportHeight(planeScoreTb[1] < planeScoreTb[2])
				elseif showClass == "planeOl" and self.report.report and self.report.report.d and self.report.report.d.guozai then
			    	local planeTb,planeScoreTb = reportVoApi:getReportPlaneOlData(self.report.report.d.guozai,self.isAttacker)
                    cellHeight = self:getReportInfoPlaneOlHeight(planeScoreTb[1] < planeScoreTb[2])
				elseif showClass == "hero" then
					local heroTb,heroScoreTb = reportVoApi:getReportHeroData(self.report.hero,self.isAttacker)
                    cellHeight = self:getReportInfoHeroHeight(heroScoreTb[1] < heroScoreTb[2])
				elseif showClass == "accessory" then
					local accessoryTab,accessoryScoreTb = reportVoApi:getReportAccessoryData(self.report.accessory,self.isAttacker)
                    cellHeight = self:getReportInfoAccessoryHeight(accessoryScoreTb[1] < accessoryScoreTb[2])
				elseif showClass == "armorMatrix" and self.showType ~= 3 then
					local armorTab,armorScoreTb = reportVoApi:getReportArmorData(self.report.armor,self.isAttacker)
                    cellHeight = self:getReportInfoArmorHeight(armorScoreTb[1] < armorScoreTb[2])
				elseif showClass == "tender" then
                    cellHeight = self:getReportInfoTenderHeight()
				elseif showClass == "superEquip" then
					local myEquip,enemyEquip = reportVoApi:getReportSuperEquipData(self.report.superEquip,self.isAttacker)
                    if self.equipCellHeight==nil then
	                    self.equipCellHeight = self:getReportInfoSEHeight(myEquip,enemyEquip)
	                end
	                cellHeight = self.equipCellHeight
				elseif showClass == "alienWeapon" and self.showType ~= 3 then
					local alienWeaponTb,alienWeaponScoreTb = reportVoApi:getReportAlienWeaponData(self.report.alienWeapon,self.isAttacker)
                    cellHeight = self:getReportInfoAlienWeaponHeight(alienWeaponScoreTb[1] < alienWeaponScoreTb[2])
                elseif showClass == "medal" then
                	local myMedal,enemyMedal = reportVoApi:getReportMedalData(self.report.badge,self.isAttacker)
                    cellHeight = self:getReportInfoMedalHeight(myMedal,enemyMedal)
				elseif showClass == "alienArms" then
                	-- local myAlienArms,enemyAlienArms = reportVoApi:getReportAlienArmsData(self.report.badge,self.isAttacker)
                    cellHeight = self:getReportInfoAlienArmsHeight()--(myAlienArms,enemyAlienArms)
                elseif showClass == "tactical" then
                	local tacticalTmp
					if self.report.report and self.report.report.d and self.report.report.d.com then
						tacticalTmp = tacticalVoApi:formatBattleTactical(self.report.report.d.com)
					end
			        local myTactical,enemyTactical = reportVoApi:getReportTacticalData(tacticalTmp,self.isAttacker)
                	cellHeight = self:getReportInfoTacticalHeight(myTactical,enemyTactical)
                elseif showClass == "zjtz" then
			        local myTactical,enemyTactical = reportVoApi:getReportZJTZData(self.report.report.d.fdq,self.isAttacker)
                	cellHeight = self.titleHeight + 50 + 2 * (120 + self.iconSpace) + G_getLS(120,150) + self.qiangduSpace
				    if myTactical[2] < enemyTactical[2] then
				    	cellHeight = cellHeight + self.btnSpace
				    end
				elseif showClass == "warDirector" then
                    cellHeight = self:getReportInfoWarDirectorHeight()
                elseif showClass == "aitroops" then
                	if self.report.aitroops then
                    	cellHeight = self:getReportInfoAIHeight()
                    end
                elseif showClass == "eliteShip" then
                    cellHeight = self:getReportInfoEliteShipHeight()
                elseif showClass == "domainTech" then
                    cellHeight = self:getReportInfoDomainTechHeight()
                elseif showClass == "reactor" then
                    cellHeight = self:getReportInfoReactorHeight() 
                elseif showClass == "airship" then
                    cellHeight = self:getReportInfoAirShipHeight()
                elseif showClass == "mecha" then
                	cellHeight = self:getReportInfoMechaHeight()
				elseif showClass == "dockRefit" then
                	cellHeight = self:getReportInfoDockRefitHeight()
				elseif showClass == "shipFormation" then
                	cellHeight = self:getReportInfoDockRefitHeight() --复用
				elseif showClass == "spy" then
					cellHeight = self:getReportInfoSpyHeight()
				elseif showClass == "warLand" then
					cellHeight = self:getReportInfoWarLandHeight()
				end
			end
		end
	end
	return cellHeight
end


--~~~~~~~~~~~~~~~~~~~TV各项内容显示 start~~~~~~~~~~~~~~~~~~~~~~~~~~~
--needTwoBg是否需要初始化双方的背景框
--bottomHeight 地下预留的高度
function reportBaseShow:showReportInfoTitle(cell,titleStr,cellHeight,needTwoBg,ownerTitle,enemyTitle,defaultTitle,bottomHeight)
	local cellWidth = G_VisibleSizeWidth - 30
	if bottomHeight == nil then
		bottomHeight = 0
	end
	local function nilFunc( ... )
		-- body
	end
	local titleBg
	if defaultTitle == true then
		titleBg=LuaCCScale9Sprite:createWithSpriteFrameName("TaskHeaderBg.png",CCRect(20, 20, 10, 10),nilFunc)
	    titleBg:setContentSize(CCSizeMake(cellWidth, 50))
    else
        titleBg = CCSprite:createWithSpriteFrameName("report_titleBg.png")
	    titleBg:setScaleX(cellWidth/titleBg:getContentSize().width)
	end
    titleBg:ignoreAnchorPointForPosition(false)
    titleBg:setAnchorPoint(ccp(0,1))
    titleBg:setPosition(ccp(0,cellHeight))
    -- titleBg:setIsSallow(false)
    cell:addChild(titleBg,1)

    local titleLb = GetTTFLabel(titleStr,30)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    -- titleLb:setPosition(getCenterPoint(titleBg))
    -- titleBg:addChild(titleLb)
    titleLb:setPosition(ccp(cellWidth/2,cellHeight-25))
    cell:addChild(titleLb,2)

    if needTwoBg then
	    local leftBg = LuaCCScale9Sprite:createWithSpriteFrameName("report_bgBlue.png",CCRect(1,1,1,1),nilFunc)
	    leftBg:setContentSize(CCSizeMake(cellWidth/2,cellHeight-50-bottomHeight))
	    leftBg:setAnchorPoint(ccp(0,0))
	    leftBg:setPosition(ccp(0,bottomHeight))
	    cell:addChild(leftBg,2)
	    leftBg:setOpacity(0)

	    local rightBg = LuaCCScale9Sprite:createWithSpriteFrameName("report_bgRed.png",CCRect(1,1,1,1),nilFunc)
	    rightBg:setContentSize(CCSizeMake(cellWidth/2,cellHeight-50-bottomHeight))
	    rightBg:setAnchorPoint(ccp(0,0))
	    rightBg:setPosition(ccp(cellWidth/2,bottomHeight))
	    cell:addChild(rightBg,3)
	    rightBg:setOpacity(0)

	    local lineSp=CCSprite:createWithSpriteFrameName("battle_result_line.png")
        lineSp:setAnchorPoint(ccp(0.5,0.5))
        lineSp:setPosition(ccp(cellWidth/2,(cellHeight-bottomHeight-50)/2+bottomHeight))
        lineSp:setScaleX((cellHeight-75-bottomHeight)/lineSp:getContentSize().width)
        lineSp:setRotation(90)
        cell:addChild(lineSp,4)

        local sizeFz=28
        if G_isLongLanguage()==true then
        	sizeFz=22
        end
        if ownerTitle then
	        local ownerLb=GetTTFLabelWrap(ownerTitle,sizeFz,CCSizeMake(leftBg:getContentSize().width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
			ownerLb:setAnchorPoint(ccp(0.5,0.5))
			ownerLb:setPosition(ccp(leftBg:getContentSize().width/2,leftBg:getContentSize().height-25))
			leftBg:addChild(ownerLb)
			ownerLb:setColor(G_ColorGreenLine)
		end
        
        if enemyTitle then
			local enemyLb=GetTTFLabelWrap(enemyTitle,sizeFz,CCSizeMake(rightBg:getContentSize().width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
			enemyLb:setAnchorPoint(ccp(0.5,0.5))
			enemyLb:setPosition(ccp(rightBg:getContentSize().width/2,rightBg:getContentSize().height-25))
			rightBg:addChild(enemyLb,2)
			enemyLb:setColor(G_ColorRed)
		end

	    return cellWidth,leftBg,rightBg
	end
    return cellWidth
end

--战报改造（地点，时间，结果）
function reportBaseShow:showReportInfo1(cell,cellHeight,showType)
	if showType and self.showType ~= showType then
		self.showType = showType
	end
	local time=self.report.time or 0

	local fightStr--战斗结果：胜利 or 失败
	local fightResult = 0-- 胜利 or 失败
	local fightColor--战斗结果颜色
	local typeStr--进攻报告还是防守报告
    local targetStr=""--战斗地点信息

    local fightStrLeft--战斗结果+进攻 or 防守
	local fightStrRight--战斗结果+进攻 or 防守
	local nameStrLeft = ""--名字
	local nameStrRight = ""

	local leftUserId = nil
	local rightUserId = nil

	local lvStrLeft--等级
	local lvStrRight

	local valueStrLeft--战斗力
	local valueStrRight--战斗力

	local aNameStrLeft--军团名字
	local aNameStrRight--军团名字

	local picLeft
	local picRight

	local vipLeft
	local vipRight

	local placeLeft
	local placeRight

	local aLandform
	local dLandform

	local isShowDomainBuidDura = false -- 是否显示海域战争建筑掉耐久
	local isInvader = false--是否显示攻打入侵军的战报

    if self.showType == 1 then
    	local isAttacker=emailVoApi:isAttacker(self.report,self.chatSender)
	    local islandType,attacker,defender,attackerAllianceName,defenderAllianceName,helpDefender,helpDefenderAllianceName,hasHelpDefender,aLandform1,dLandform1,landform,richLevel,cityBoom,fromWay=reportVoApi:formatReportData(self.report)
    	aLandform = aLandform1
    	dLandform = dLandform1
    	if islandType == 100 then
    		isInvader = true
    	end
    	if (self.report.isVictory==1 and isAttacker == true) or (self.report.isVictory ~= 1 and isAttacker == false) then--战斗胜利
			fightStr = getlocal("report_optimize_fight_win")
			fightResult = 1
			fightStrLeft = getlocal("report_optimize_fight_win")
			fightStrRight = getlocal("report_optimize_fight_defeated")
			fightColor = G_ColorGreenLine
		else
			fightStr = getlocal("report_optimize_fight_defeated")
			fightResult = 0
			fightStrLeft = getlocal("report_optimize_fight_defeated")
			fightStrRight = getlocal("report_optimize_fight_win")
			fightColor = G_ColorRed
		end
		
	    
	    if isAttacker == true then
	    	typeStr = getlocal("report_optimize_reportType1")
	    	fightStrLeft = fightStrLeft.."("..getlocal("RankScene_attack")..")"
	    	fightStrRight = fightStrRight.."("..getlocal("fight_content_defende_type")..")"
	    	placeLeft = self.report.attackerPlace
	    	placeRight = self.report.place
	    else
	        typeStr = getlocal("report_optimize_reportType2")
	        fightStrLeft = fightStrLeft.."("..getlocal("fight_content_defende_type")..")"
	        fightStrRight = fightStrRight.."("..getlocal("RankScene_attack")..")"

	        placeLeft = self.report.place
	    	placeRight = self.report.attackerPlace
	    end

	    
		if islandType==7 then
			local rebelData=self.report.rebel or {}
			local rebelLv=rebelData.rebelLv or 0
			local rebelID=rebelData.rebelID or 0
			local target=G_getIslandName(islandType,nil,rebelLv,rebelID)
			if self.chatSender then
				targetStr = target
				placeLeft = nil
				placeRight = nil
			else
				targetStr = getlocal("collect_border_name_loc",{target,self.report.place.x,self.report.place.y})
		    end
		    
		    if self.report.attacker then
				nameStrLeft=self.report.attacker.name
				lvStrLeft=self.report.attacker.level
				aNameStrLeft=self.report.attacker.allianceName
				valueStrLeft=self.report.attacker.fc
				vipLeft=self.report.attacker.vip
				picLeft=self.report.attacker.pic
			end
			nameStrRight = target
			lvStrRight = rebelLv
			picRight="rebelPic.png"
		    if G_getBHVersion()==2 then
			    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/banhao_change.plist")
		        picRight = "rebelPic_banhao.png"
		    end
		elseif islandType==8 then
			local target=G_getIslandName(islandType,nil,self.report.level)
			if self.chatSender then
				targetStr = target
				placeLeft = nil
				placeRight = nil
			else
				targetStr = getlocal("collect_border_name_loc",{target,self.report.place.x,self.report.place.y})
		    end

		    if self.report.attacker then
				nameStrLeft=self.report.attacker.name
				lvStrLeft=self.report.attacker.level
				aNameStrLeft=self.report.attacker.allianceName
				valueStrLeft=self.report.attacker.fc
				vipLeft=self.report.attacker.vip
				picLeft=self.report.attacker.pic
			end
			nameStrRight = target
			lvStrRight = self.report.level
			picRight = heroTrialVoApi:getTrialPointIcon(self.report.level)
		else
			local target=""
			if isAttacker==true then
				if self.report.attacker then
					nameStrLeft=self.report.attacker.name
					lvStrLeft=self.report.attacker.level
					aNameStrLeft=self.report.attacker.allianceName
					valueStrLeft=self.report.attacker.fc
					vipLeft=self.report.attacker.vip
					picLeft=self.report.attacker.pic

					leftUserId = self.report.attacker.id
				end

				if hasHelpDefender == true and self.report.helpDefenderInfo then
                    nameStrRight=self.report.helpDefender
					lvStrRight=self.report.helpDefenderInfo.level
					aNameStrRight=helpDefenderAllianceName
					valueStrRight=self.report.helpDefenderInfo.fc
					vipRight=self.report.helpDefenderInfo.vip
					picRight=self.report.helpDefenderInfo.pic

					rightUserId = self.report.helpDefenderInfo.id
				elseif self.report.defender then
					nameStrRight=self.report.defender.name
					lvStrRight=self.report.defender.level
					aNameStrRight=self.report.defender.allianceName
					valueStrRight=self.report.defender.fc
					vipRight=self.report.defender.vip
					picRight=self.report.defender.pic

					rightUserId = self.report.defender.id
				end
				if islandType==6 then
					target=defender
				elseif islandType<6 then
					
					local nameStr=G_getIslandName(islandType)
					if base.wl==1 and base.goldmine==1 and self.report.goldMineLv and self.report.goldMineLv>0 then
						local mineName=worldBaseVoApi:getMineNameByType(islandType)
						nameStr=getlocal("bountiful")..mineName
					end
					target = nameStr
					if self.report.islandOwner>0 then
					else
						nameStrRight=nameStr
						lvStrRight = self.report.level
						picRight="world_island_"..islandType..".png"
					end
				elseif islandType==9 then
					target = allianceDomainVoApi:getBuildNameForWorld(self.report.domainType)
					if self.report.domainBuildDura==1 then
						isShowDomainBuidDura = true
					end
				elseif islandType==103 then
					lvStrRight = nil
				end

				if self.chatSender then
					targetStr = target
					placeLeft = nil
					placeRight = nil
				else
					targetStr = getlocal("collect_border_name_loc",{target,self.report.place.x,self.report.place.y})
				end
			else
				if self.report.attacker then
					nameStrRight=self.report.attacker.name
					lvStrRight=self.report.attacker.level
					aNameStrRight=self.report.attacker.allianceName
					valueStrRight=self.report.attacker.fc
					vipRight=self.report.attacker.vip
					picRight=self.report.attacker.pic

					rightUserId = self.report.attacker.id
				end

				if hasHelpDefender == true and self.report.helpDefenderInfo then
                    nameStrLeft=self.report.helpDefender
					lvStrLeft=self.report.helpDefenderInfo.level
					aNameStrLeft=helpDefenderAllianceName
					valueStrLeft=self.report.helpDefenderInfo.fc
					vipLeft=self.report.helpDefenderInfo.vip
					picLeft=self.report.helpDefenderInfo.pic

					leftUserId = self.report.helpDefenderInfo.id
				elseif self.report.defender then
					nameStrLeft=self.report.defender.name
					lvStrLeft=self.report.defender.level
					aNameStrLeft=self.report.defender.allianceName
					valueStrLeft=self.report.defender.fc
					vipLeft=self.report.defender.vip
					picLeft=self.report.defender.pic

					leftUserId = self.report.defender.id
				end


				if islandType==6 then
					target=defender
				elseif islandType<6 then
					local nameStr=G_getIslandName(islandType)
					if base.wl==1 and base.goldmine==1 and self.report.goldMineLv and self.report.goldMineLv>0 then
						local mineName=worldBaseVoApi:getMineNameByType(islandType)
						nameStr=getlocal("bountiful")..mineName
					end
					target = nameStr
				elseif islandType==9 then
					target = allianceDomainVoApi:getBuildNameForWorld(self.report.domainType)
				end

				if self.chatSender then
					targetStr=target
					placeLeft = nil
					placeRight = nil
				else
					targetStr=getlocal("collect_border_name_loc",{target,self.report.place.x,self.report.place.y})
				end
			end
		end
    elseif self.showType == 2 then
    	typeStr = getlocal("report_optimize_reportType_arena")
    	if self.report.grade~=nil then -- 巅峰竞技场
    		typeStr = getlocal("peakArena_reportTitle")
    	end
    	if self.report.isVictory==1 then--战斗胜利
			fightStr = getlocal("report_optimize_fight_win")
			fightResult = 1
			fightStrLeft = getlocal("report_optimize_fight_win")
			fightStrRight = getlocal("report_optimize_fight_defeated")
			fightColor = G_ColorGreenLine
		else
			fightStr = getlocal("report_optimize_fight_defeated")
			fightResult = 0
			fightStrLeft = getlocal("report_optimize_fight_defeated")
			fightStrRight = getlocal("report_optimize_fight_win")
			fightColor = G_ColorRed
		end

		local isAttacker
		if self.report.type==1 then
			isAttacker=true
		else
			isAttacker=false
		end	
	    
	    if isAttacker == true then
	    	fightStrLeft = fightStrLeft.."("..getlocal("RankScene_attack")..")"
	    	fightStrRight = fightStrRight.."("..getlocal("fight_content_defende_type")..")"
	    	placeLeft = self.report.attackerPlace
	    	placeRight = self.report.place
	    else
	        fightStrLeft = fightStrLeft.."("..getlocal("fight_content_defende_type")..")"
	        fightStrRight = fightStrRight.."("..getlocal("RankScene_attack")..")"

	        placeLeft = self.report.place
	    	placeRight = self.report.attackerPlace
	    end

	    
		nameStrLeft=self.report.name
		nameStrRight=self.report.enemyName
		if isAttacker==true then
			if self.report.userinfo and self.report.userinfo[1] then
				vipLeft = self.report.userinfo[1][1]
				valueStrLeft=self.report.userinfo[1][2]
				lvStrLeft=self.report.userinfo[1][3]
				aNameStrLeft=self.report.userinfo[1][4]
			end
			
			picLeft=self.report.attackerPic
			picRight = self.report.defenserPic
			if self.report.userinfo and self.report.userinfo[2] and SizeOfTable(self.report.userinfo[2]) > 0 then
				vipRight = self.report.userinfo[2][1]
				valueStrRight=self.report.userinfo[2][2]
				lvStrRight=self.report.userinfo[2][3]
				aNameStrRight=self.report.userinfo[2][4]
			elseif self.report.report and self.report.report.p and self.report.report.p[1] and tonumber(self.report.report.p[1][1]) then
				local sid = "s" .. tonumber(self.report.report.p[1][1])
				valueStrRight = arenanpcCfg[sid].Fighting
				lvStrRight = arenanpcCfg[sid].level
				picRight = {1,"",""}
			end
			
		else
			if self.report.userinfo and self.report.userinfo[1] then
				vipRight = self.report.userinfo[1][1]
				valueStrRight=self.report.userinfo[1][2]
				lvStrRight=self.report.userinfo[1][3]
				aNameStrRight=self.report.userinfo[1][4]
			end
			-- nameStrRight=self.report.name
			picRight=self.report.attackerPic
			if self.report.userinfo and self.report.userinfo[2] then
				vipLeft = self.report.userinfo[2][1]
				valueStrLeft=self.report.userinfo[2][2]
				lvStrLeft=self.report.userinfo[2][3]
				aNameStrLeft=self.report.userinfo[2][4]	
			end
			-- nameStrLeft=self.report.enemyName
			picLeft = self.report.defenserPic
		end

	elseif self.showType == 3 then
		typeStr = getlocal("report_optimize_reportType_expedition")
		nameStrLeft = self.report.name or ""
		nameStrRight = self.report.enemyName or ""
		lvStrRight = self.report.enemyLevel
		picLeft = self.report.attackerPic
		picRight = self.report.defenserPic
		if self.report.userinfo and self.report.userinfo[1] then
			vipLeft = self.report.userinfo[1][1]
			valueStrLeft=self.report.userinfo[1][2]
			lvStrLeft=self.report.userinfo[1][3]
			aNameStrLeft=self.report.userinfo[1][4]
		end
		if self.report.userinfo and self.report.userinfo[2] then
			vipRight = self.report.userinfo[2][1]
			valueStrRight=self.report.userinfo[2][2]
			aNameStrRight=self.report.userinfo[2][4]	
		end

		--被攻击方是npc(头像信息)
		if self.report.enemyId == 0 and type(picRight) == "table" and picRight[1] and type(picRight[1]) == "string" and picRight[1] ~= "" then
			picRight = picRight[1]
		end

		if self.report.isVictory==1 then--战斗胜利
			fightStr = getlocal("report_optimize_fight_win")
			fightResult = 1
			fightStrLeft = getlocal("report_optimize_fight_win")
			fightStrRight = getlocal("report_optimize_fight_defeated")
			fightColor = G_ColorGreenLine
		else
			fightStr = getlocal("report_optimize_fight_defeated")
			fightResult = 0
			fightStrLeft = getlocal("report_optimize_fight_defeated")
			fightStrRight = getlocal("report_optimize_fight_win")
			fightColor = G_ColorRed
		end	
	    
	    fightStrLeft = fightStrLeft.."("..getlocal("RankScene_attack")..")"
		fightStrRight = fightStrRight.."("..getlocal("fight_content_defende_type")..")"

	elseif self.showType == 4 then--异星武器掠夺
        typeStr = getlocal("report_optimize_reportType_rob")
	    nameStrLeft=self.report.name
		nameStrRight=self.report.enemyName
		picLeft = self.report.attackerPic
        picRight = self.report.defenserPic

        if self.report.report and self.report.report.p then
        	local npc = self.report.report.p[1]
        	if npc and npc[1] then
        		local firstStr = string.sub(npc[1],1,4)
				if firstStr=="npc_" then
					local pic = alienWeaponTradeVoApi:getRobHeadPic(npc[1])
					-- print("~~~~~~~~pic: ", pic)
		        	picRight = {pic,"",""}
		        end
            end
        end

        if self.report.userinfo and self.report.userinfo[1] then
			vipLeft = self.report.userinfo[1][1]
			valueStrLeft=self.report.userinfo[1][2]
			lvStrLeft=self.report.userinfo[1][3]
			aNameStrLeft=self.report.userinfo[1][4]
		end
		if self.report.userinfo and self.report.userinfo[2] then
			vipRight = self.report.userinfo[2][1]
			valueStrRight=self.report.userinfo[2][2]
			lvStrRight=self.report.userinfo[2][3]
			aNameStrRight=self.report.userinfo[2][4]	
		end

        if self.report.isVictory==1 then--战斗胜利
			fightStr = getlocal("report_optimize_fight_win")
			fightResult = 1
			fightStrLeft = getlocal("report_optimize_fight_win")
			fightStrRight = getlocal("report_optimize_fight_defeated")
			fightColor = G_ColorGreenLine
            
            targetStr = getlocal("report_optimize_robSuccess")
		else
			fightStr = getlocal("report_optimize_fight_defeated")
			fightResult = 0
			fightStrLeft = getlocal("report_optimize_fight_defeated")
			fightStrRight = getlocal("report_optimize_fight_win")
			fightColor = G_ColorRed
            
            targetStr = getlocal("report_optimize_robFail")
		end
		
		fightStrLeft = fightStrLeft.."("..getlocal("RankScene_attack")..")"
		fightStrRight = fightStrRight.."("..getlocal("fight_content_defende_type")..")"
	elseif self.showType == 5 then--异星武器护航
        typeStr = getlocal("report_optimize_reportType_trade")
        nameStrLeft=self.report.name
		nameStrRight=self.report.enemyName
		picLeft = self.report.defenserPic
        picRight = self.report.attackerPic

        if self.report.userinfo and self.report.userinfo[2] then
			vipLeft = self.report.userinfo[2][1]
			valueStrLeft=self.report.userinfo[2][2]
			lvStrLeft=self.report.userinfo[2][3]
			aNameStrLeft=self.report.userinfo[2][4]
		end
		if self.report.userinfo and self.report.userinfo[1] then
			vipRight = self.report.userinfo[1][1]
			valueStrRight=self.report.userinfo[1][2]
			lvStrRight=self.report.userinfo[1][3]
			aNameStrRight=self.report.userinfo[1][4]	
		end

        if self.report.isVictory==1 then--战斗胜利
			fightStr = getlocal("report_optimize_fight_win")
			fightResult = 1
			fightStrLeft = getlocal("report_optimize_fight_win")
			fightStrRight = getlocal("report_optimize_fight_defeated")
			fightColor = G_ColorGreenLine
            
            targetStr = getlocal("report_optimize_tradeSuccess")
		else
			fightStr = getlocal("report_optimize_fight_defeated")
			fightResult = 0
			fightStrLeft = getlocal("report_optimize_fight_defeated")
			fightStrRight = getlocal("report_optimize_fight_win")
			fightColor = G_ColorRed
            
            targetStr = getlocal("report_optimize_tradeFail")
		end
		
		fightStrLeft = fightStrLeft.."("..getlocal("fight_content_defende_type")..")"
		fightStrRight = fightStrRight.."("..getlocal("RankScene_attack")..")"
	elseif self.showType == 6 then--军团锦标赛军团战
    	if self.report.isVictory==true then--战斗胜利
			fightStr = getlocal("report_optimize_fight_win")
			fightResult = 1
			fightStrLeft = getlocal("report_optimize_fight_win")
			fightStrRight = getlocal("report_optimize_fight_defeated")
			fightColor = G_ColorGreenLine
		else
			fightStr = getlocal("report_optimize_fight_defeated")
			fightResult = 0
			fightStrLeft = getlocal("report_optimize_fight_defeated")
			fightStrRight = getlocal("report_optimize_fight_win")
			fightColor = G_ColorRed
		end	    
	    typeStr = championshipWarVoApi:getRoundTitle(self.report.round)
        
        if self.report.type == 1 then
	    	fightStrLeft = fightStrLeft.."("..getlocal("RankScene_attack")..")"
	    	fightStrRight = fightStrRight.."("..getlocal("fight_content_defende_type")..")"
		else
            fightStrLeft = fightStrLeft.."("..getlocal("fight_content_defende_type")..")"
	    	fightStrRight = fightStrRight.."("..getlocal("RankScene_attack")..")"
		end
		if self.report.myInfo then
			nameStrLeft=self.report.myInfo.name
			lvStrLeft=self.report.myInfo.level
			aNameStrLeft=self.report.myInfo.allianceName
			valueStrLeft=self.report.myInfo.fight
			vipLeft=self.report.myInfo.vip
			picLeft=self.report.myInfo.pic
		end

		if self.report.enemyInfo then
			nameStrRight=self.report.enemyInfo.name
			lvStrRight=self.report.enemyInfo.level
			aNameStrRight=self.report.enemyInfo.allianceName
			valueStrRight=self.report.enemyInfo.fight
			vipRight=self.report.enemyInfo.vip
			picRight=self.report.enemyInfo.pic
		end
	elseif self.showType == 8 or self.showType==G_FIGHT_TYPE_LLDJ then--资源战
		typeStr = getlocal("resourceWar_lb22")
    	if self.report.isVictory==1 then--战斗胜利
			fightStr = getlocal("report_optimize_fight_win")
			fightResult = 1
			fightStrLeft = getlocal("report_optimize_fight_win")
			fightStrRight = getlocal("report_optimize_fight_defeated")
			fightColor = G_ColorGreenLine
		else
			fightStr = getlocal("report_optimize_fight_defeated")
			fightResult = 0
			fightStrLeft = getlocal("report_optimize_fight_defeated")
			fightStrRight = getlocal("report_optimize_fight_win")
			fightColor = G_ColorRed
		end

		local isAttacker
		if self.report.type==1 then
			isAttacker=true
		else
			isAttacker=false
		end	

	    if isAttacker == true then
	    	fightStrLeft = fightStrLeft.."("..getlocal("RankScene_attack")..")"
	    	fightStrRight = fightStrRight.."("..getlocal("fight_content_defende_type")..")"
	    	-- placeLeft = self.report.posStr
	    	-- placeRight = self.report.place
	    else
	        fightStrLeft = fightStrLeft.."("..getlocal("fight_content_defende_type")..")"
	        fightStrRight = fightStrRight.."("..getlocal("RankScene_attack")..")"

	        -- placeLeft = self.report.place
	    	-- placeRight = self.report.posStr
	    end

	    
		nameStrLeft=self.report.name
		nameStrRight=self.report.enemyName
		if isAttacker==true then
			if self.report.userinfo and self.report.userinfo[1] then
				vipLeft = self.report.userinfo[1][1]
				valueStrLeft=self.report.userinfo[1][2]
				lvStrLeft=self.report.userinfo[1][3]
				aNameStrLeft=self.report.userinfo[1][4]
			end
			
			picLeft=self.report.attackerPic
			picRight = self.report.defenserPic
			if self.report.userinfo and self.report.userinfo[2] and SizeOfTable(self.report.userinfo[2]) > 0 then
				vipRight = self.report.userinfo[2][1]
				valueStrRight=self.report.userinfo[2][2]
				lvStrRight=self.report.userinfo[2][3]
				aNameStrRight=self.report.userinfo[2][4]
			elseif self.report.report and self.report.report.p and self.report.report.p[1] and tonumber(self.report.report.p[1][1]) then
				local sid = "s" .. tonumber(self.report.report.p[1][1])
				valueStrRight = arenanpcCfg[sid].Fighting
				lvStrRight = arenanpcCfg[sid].level
				picRight = {1,"",""}
			end
			
		else
			if self.report.userinfo and self.report.userinfo[1] then
				vipRight = self.report.userinfo[1][1]
				valueStrRight=self.report.userinfo[1][2]
				lvStrRight=self.report.userinfo[1][3]
				aNameStrRight=self.report.userinfo[1][4]
			end
			-- nameStrRight=self.report.name
			picRight=self.report.attackerPic
			if self.report.userinfo and self.report.userinfo[2] then
				vipLeft = self.report.userinfo[2][1]
				valueStrLeft=self.report.userinfo[2][2]
				lvStrLeft=self.report.userinfo[2][3]
				aNameStrLeft=self.report.userinfo[2][4]	
			end
			-- nameStrLeft=self.report.enemyName
			picLeft = self.report.defenserPic
		end
	end

	local fontSize = G_getLS(20,16)

	--显示上
	local function nilFunc()

	end
	local bgSp=LuaCCScale9Sprite:createWithSpriteFrameName("report_resultBg.png",CCRect(25, 20, 1, 1),nilFunc)
	local bgWidth = self.totalWidth
	local bgAddHeight = 0
	if self.report and self.report.islandType == 8 then
		bgAddHeight = 50
		bgSp:setContentSize(CCSizeMake(bgWidth,240))

        local heroTrialData=self.report.heroTrialData or {}
		local leftLife=heroTrialData.leftLife
		local taskOver=(leftLife==0) and 1 or 0--任务是否完成
		local heroId
        if heroTrialData.task then
        	local taskArr = Split(heroTrialData.task,"_")
			heroId=tostring(taskArr[1]) --任务对应的将领id 
		end
		local playerName = heroTrialData.ownName

		local lbY = 20
        local jieguoStr = ""
        local jieguoColor = G_ColorGreenLine
        if self.report.isMyTask==false then--别人的任务目标点
        	if taskOver == 1 then
        		jieguoStr = getlocal("heroTrial_email_win")
        	else
				jieguoStr = getlocal("heroTrial_email_fail")
				jieguoColor = G_ColorRed
			end
			local overLb=GetTTFLabelWrap(jieguoStr,fontSize,CCSizeMake(bgWidth - 40,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
			overLb:setAnchorPoint(ccp(0,0))
			overLb:setPosition(20,lbY)
			overLb:setColor(jieguoColor)
			bgSp:addChild(overLb)
			lbY = lbY + overLb:getContentSize().height + 10

        	local helpLb=GetTTFLabelWrap(getlocal("heroTrial_email_help",{playerName}),fontSize,CCSizeMake(bgWidth - 40,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
			helpLb:setAnchorPoint(ccp(0,0))
			helpLb:setPosition(20,lbY)
			bgSp:addChild(helpLb)

			lbY = lbY + helpLb:getContentSize().height + 10

        else
        	
        	if taskOver == 1 then
                --  local gotoLb=GetTTFLabelWrap(getlocal("heroTrial_email_toGetReward"),25,CCSizeMake(bgWidth - 40,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
				-- gotoLb:setAnchorPoint(ccp(0,0))
				-- gotoLb:setPosition(20,lbY)
				-- bgSp:addChild(gotoLb)
				-- lbY = lbY + gotoLb:getContentSize().height + 10
				jieguoStr = getlocal("heroTrial_email_win")
			else
				jieguoStr = getlocal("heroTrial_email_fail")
				jieguoColor = G_ColorRed
			end
			local overLb=GetTTFLabelWrap(jieguoStr,fontSize,CCSizeMake(bgWidth - 40,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
			overLb:setAnchorPoint(ccp(0,0))
			overLb:setPosition(20,lbY)
			overLb:setColor(jieguoColor)
			bgSp:addChild(overLb)

			lbY = lbY + overLb:getContentSize().height + 10

        	local fromLb=GetTTFLabelWrap(getlocal("heroTrial_email_my",{heroVoApi:getHeroName(heroId)}),fontSize,CCSizeMake(bgWidth - 40,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
			fromLb:setAnchorPoint(ccp(0,0))
			fromLb:setPosition(20,lbY)
			bgSp:addChild(fromLb)
			lbY = lbY + fromLb:getContentSize().height + 10
        end

        local lineSp=CCSprite:createWithSpriteFrameName("battle_result_line.png")
		lineSp:setScale(bgWidth/lineSp:getContentSize().width)
		lineSp:setPosition(ccp(bgWidth/2,lbY))
		bgSp:addChild(lineSp)
    else
    	bgSp:setContentSize(CCSizeMake(bgWidth,140))
	end

    if fightResult == 1 then
        iconSp = CCSprite:createWithSpriteFrameName("SuccessHeader.png")
    else
    	iconSp = CCSprite:createWithSpriteFrameName("LoseHeader.png")--GraySprite:createWithSpriteFrameName("report_resultIcon.png")
    end
    iconSp:setScale(0.5)
    iconSp:setAnchorPoint(ccp(0.5,0.5))
    iconSp:setPosition(ccp(bgWidth/2,bgSp:getContentSize().height))
    bgSp:addChild(iconSp)

    if fightStr then
	    local fightLb = GetTTFLabel(fightStr,30)
	    fightLb:setAnchorPoint(ccp(0,0.5))
	    if self.showType == 1 then
	    	fightLb:setAnchorPoint(ccp(0,0))
	    end
	    if fightColor then
		    fightLb:setColor(fightColor)
		end
	    fightLb:setPosition(ccp(20,bgSp:getContentSize().height/2 + bgAddHeight))
	    bgSp:addChild(fightLb)
	end

    local landformStartY = bgSp:getContentSize().height/2 + bgAddHeight
    if aLandform and aLandform~="" then
    	local aLandformLb = GetTTFLabel(getlocal("report_optimize_aLandform",{aLandform}),fontSize)
    	aLandformLb:setAnchorPoint(ccp(0,1))
    	aLandformLb:setPosition(ccp(20,landformStartY))
	    bgSp:addChild(aLandformLb)

	    landformStartY = landformStartY - aLandformLb:getContentSize().height
	end

	if dLandform and dLandform~="" then
		local dLandformLb = GetTTFLabel(getlocal("report_optimize_dLandform",{dLandform}),fontSize)
    	dLandformLb:setAnchorPoint(ccp(0,1))
    	dLandformLb:setPosition(ccp(20,landformStartY))
	    bgSp:addChild(dLandformLb)
	end

    local typeLb = GetTTFLabel(typeStr,fontSize)
    typeLb:setAnchorPoint(ccp(1,0))
    typeLb:setColor(G_ColorYellow2)
    typeLb:setPosition(ccp(bgSp:getContentSize().width - 10,bgSp:getContentSize().height/2 + 20 + bgAddHeight))
    bgSp:addChild(typeLb)

    local timeLb = GetTTFLabel(G_getDataTimeStr(time),fontSize)
    timeLb:setAnchorPoint(ccp(1,0.5))
    timeLb:setPosition(ccp(bgSp:getContentSize().width - 10,bgSp:getContentSize().height/2 + bgAddHeight))
    bgSp:addChild(timeLb)

    if self.showType == 2 then
    	local rankLbX = bgSp:getContentSize().width - 10
	    local rankLbY = bgSp:getContentSize().height/2 - 30 + bgAddHeight
	    local rankChangeLb
	    if self.report.rankChange==0 then--不变
			if self.report.grade and self.report.rank then
				rankChangeLb = GetTTFLabel(peakArenaVoApi:getGradeChangeStr(self.report.grade,self.report.rank),fontSize)
			else
				rankChangeLb = GetTTFLabel(getlocal("report_optimize_arena_noRankChange"),fontSize)
			end
		else
			rankChangeLb = GetTTFLabel(")",fontSize)
			local nowRank = arenaVoApi:getRanking()
			local beforeRank,rankColor,arrowPic

			if self.report.rankChange>0 then--上升(排名靠前 变小)
				beforeRank = nowRank + self.report.rankChange
				rankColor = G_ColorGreenLine
				arrowPic = "heroArrowRight.png"
			else--下降
				beforeRank = nowRank - math.abs(self.report.rankChange)
				rankColor = G_ColorRed
				arrowPic = "heroArrowRight.png"--这里下降了其实应该用个红色的箭头
			end
			local nowRankLb = GetTTFLabel(nowRank,fontSize)
			nowRankLb:setAnchorPoint(ccp(1,0.5))
			nowRankLb:setPosition(ccp(rankLbX-rankChangeLb:getContentSize().width,rankLbY))
			bgSp:addChild(nowRankLb)
			nowRankLb:setColor(rankColor)

			local arrow = CCSprite:createWithSpriteFrameName(arrowPic)
			arrow:setScale(10/arrow:getContentSize().width)
			arrow:setPosition(ccp(nowRankLb:getPositionX()-nowRankLb:getContentSize().width-5,rankLbY))
			bgSp:addChild(arrow)

			local beforeRankLb = GetTTFLabel(beforeRank,fontSize)
			beforeRankLb:setAnchorPoint(ccp(1,0.5))
			beforeRankLb:setPosition(ccp(arrow:getPositionX()-5,rankLbY))
			bgSp:addChild(beforeRankLb)
			beforeRankLb:setColor(rankColor)

	        local rankChangeLb1 = GetTTFLabel(getlocal("report_optimize_arena_rankChange").."(",fontSize)
	        rankChangeLb1:setAnchorPoint(ccp(1,0.5))
		    rankChangeLb1:setPosition(ccp(beforeRankLb:getPositionX()-beforeRankLb:getContentSize().width,rankLbY))
		    bgSp:addChild(rankChangeLb1)
		end

	    rankChangeLb:setAnchorPoint(ccp(1,0.5))
	    rankChangeLb:setPosition(ccp(rankLbX,rankLbY))
	    bgSp:addChild(rankChangeLb)
    elseif self.showType == 3 and self.report.place then
    	local placeLb = GetTTFLabel(getlocal("report_optimize_expedition_place",{self.report.place}),fontSize)
	    placeLb:setAnchorPoint(ccp(1,1))
	    placeLb:setPosition(ccp(bgSp:getContentSize().width - 10,bgSp:getContentSize().height/2 - 20 + bgAddHeight))
	    bgSp:addChild(placeLb)
	elseif self.showType == 8 then
    	local rankLbX = bgSp:getContentSize().width - 10
	    local rankLbY = bgSp:getContentSize().height/2 - 30 + bgAddHeight
	    local rankChangeLb = GetTTFLabel(self.report.posStr,fontSize)
	    rankChangeLb:setAnchorPoint(ccp(1,0.5))
	    rankChangeLb:setPosition(ccp(rankLbX,rankLbY))
	    bgSp:addChild(rankChangeLb)
	-- elseif self.showType==G_FIGHT_TYPE_LLDJ and self.report.score then
	-- 	local rankLbX = bgSp:getContentSize().width - 10
	--     local rankLbY = bgSp:getContentSize().height/2 - 30 + bgAddHeight
	--     local rankChangeLb = GetTTFLabel(getlocal("lldj_fight_report_desc", {self.report.score}),fontSize)
	--     rankChangeLb:setAnchorPoint(ccp(1,0.5))
	--     rankChangeLb:setPosition(ccp(rankLbX,rankLbY))
	--     bgSp:addChild(rankChangeLb)
    elseif targetStr then
    	local targetColor = G_ColorWhite
    	if isShowDomainBuidDura==true then
    		targetStr = targetStr..getlocal("allianceDomain_war_report_dura",{allianceDomainWar.winOne.."%%"})
    		targetColor = G_ColorRed
    	elseif isInvader == true then
    		targetStr = getlocal("invader_enemyName")..targetStr
    	end
	    local targetLb = GetTTFLabel(targetStr,fontSize)
	    targetLb:setAnchorPoint(ccp(1,1))
	    targetLb:setPosition(ccp(bgSp:getContentSize().width - 10,bgSp:getContentSize().height/2 - 20 + bgAddHeight))
	    targetLb:setColor(targetColor)
	    bgSp:addChild(targetLb)
	end


    --显示下
    local rect=CCSizeMake(bgWidth,200)
    
	local blackBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),nilFunc)
	blackBg:setContentSize(rect)
	bgSp:setAnchorPoint(ccp(0,0))
	bgSp:setPosition(ccp(0,rect.height))
	blackBg:addChild(bgSp)

	local leftBg = LuaCCScale9Sprite:createWithSpriteFrameName("report_bgBlue.png",CCRect(1,1,1,1),nilFunc)
    leftBg:setContentSize(CCSizeMake(bgWidth/2,rect.height))
    leftBg:setAnchorPoint(ccp(0,0))
    leftBg:setPosition(ccp(0,0))
    blackBg:addChild(leftBg,1)

    local rightBg = LuaCCScale9Sprite:createWithSpriteFrameName("report_bgRed.png",CCRect(1,1,1,1),nilFunc)
    rightBg:setContentSize(CCSizeMake(bgWidth/2,rect.height))
    rightBg:setAnchorPoint(ccp(0,0))
    rightBg:setPosition(ccp(bgWidth/2,0))
    blackBg:addChild(rightBg,2)

    local startX = leftBg:getContentSize().width
    local startY = leftBg:getContentSize().height-10
    local fightLbLeft = GetTTFLabel(fightStrLeft,fontSize)
	fightLbLeft:setAnchorPoint(ccp(1,1))
	leftBg:addChild(fightLbLeft)
	fightLbLeft:setPosition(ccp(startX-5,startY))
	fightLbLeft:setColor(fightColor)

	local fightLbRight = GetTTFLabel(fightStrRight,fontSize)
	fightLbRight:setAnchorPoint(ccp(0,1))
	rightBg:addChild(fightLbRight)
	fightLbRight:setPosition(ccp(5,startY))
	if fightColor == G_ColorGreenLine then
		fightLbRight:setColor(G_ColorRed)
	else
		fightLbRight:setColor(G_ColorGreenLine)
	end

    
    startY = startY - fightLbLeft:getContentSize().height - 10

    local nameLbLeft = GetTTFLabel(nameStrLeft,fontSize)
	nameLbLeft:setAnchorPoint(ccp(1,1))
	leftBg:addChild(nameLbLeft)
	nameLbLeft:setPosition(ccp(startX-5,startY))

	if isInvader == true then
		nameStrRight = invaderVoApi:getRobotNameStr(nameStrRight)
	end
	if self.report.islandType==10 then -- 联合军演npc
		nameStrRight = unionDrillVoApi:getNpcName("n"..rightUserId,nameStrRight)
	elseif self.report.islandType==G_landType_alienMoster then -- 异星怪兽
		valueStrRight = alienMonsterVoApi:getMonsterPower(nameStrRight)
		nameStrRight = alienMonsterVoApi:getMonsterNameStr_new(self.report)
	elseif self.report.islandType==G_landType_omegaTeam then -- 欧米伽小队
		nameStrRight = omegaTeamVoApi:getOmegaTeamName()

		local omegaBoss = self.report.omegaBoss
		-- 伤害值
		local dmg = omegaBoss.reduceLife
		local attNum = omegaBoss.attNum
		local reduceLife = FormatNumber(tonumber(dmg) or 0)
		if attNum > 1 then
			reduceLife = reduceLife .. "x" .. attNum
		end

		nameStrRight = nameStrRight..("-" .. reduceLife)
	elseif self.report.islandType==G_landType_infoStation_t1 or self.report.islandType==G_landType_infoStation_t2 or self.report.islandType==G_landType_infoStation_t3 or self.report.islandType==G_landType_infoStation_t4 then
		valueStrRight = 0
		nameStrRight = infoStationVoApi:getMapNpcName(self.report.islandType)
		lvStrRight = nil
	elseif self.report.islandType==G_landType_acYlc_t1 or self.report.islandType==G_landType_acYlc_t3 then
		valueStrRight = 0
		nameStrRight = acYlcVoApi:getMapNpcName(self.report.islandType)
		lvStrRight = nil
	elseif self.report.islandType==G_landType_acYlbd then
		valueStrRight = self.report.ylbdMonster.reduceLife -- 造成伤害
		local mLv = self.report.ylbdMonster.bType
		nameStrRight = getlocal("ac_ylbd_lb_rewardTitle1")
		lvStrRight = self.report.ylbdMonster.lv
	elseif self.report.islandType==G_landType_YbtzMonster then
		valueStrRight = 0
		local mInfo = Split(self.report.defender.id, "-") -- 难度-等级
		local mGrade,mLv = mInfo[1], mInfo[2]
		nameStrRight = getlocal("ybtz_lb_mName")
		lvStrRight = mLv
	elseif self.report.islandType==G_landType_YbtzBoss then
		valueStrRight = nil
		local bGrade = self.report.defender.id or 1
		nameStrRight = getlocal("ybtz_lb_bName")
		lvStrRight = bGrade
	end
	local nameLbRight = GetTTFLabel(nameStrRight,fontSize)
	nameLbRight:setAnchorPoint(ccp(0,1))
	rightBg:addChild(nameLbRight)
	nameLbRight:setPosition(ccp(5,startY))

	startY = startY - nameLbLeft:getContentSize().height - 10

    local lvSpace = 0
    if lvStrLeft then
	    local lvLbLeft = GetTTFLabel(G_LV()..lvStrLeft,fontSize)
		lvLbLeft:setAnchorPoint(ccp(1,1))
		leftBg:addChild(lvLbLeft)
		lvLbLeft:setPosition(ccp(startX-5,startY))
		lvSpace = lvLbLeft:getContentSize().height
	end
    
    if lvStrRight then
		local lvLbRight = GetTTFLabel(G_LV()..lvStrRight,fontSize)
		lvLbRight:setAnchorPoint(ccp(0,1))
		rightBg:addChild(lvLbRight)
		lvLbRight:setPosition(ccp(5,startY))
		if lvSpace == 0 then
			lvSpace = lvLbRight:getContentSize().height
		end
	end

	startY = startY - lvSpace - 10
    
    local valueSpace = 0
    if valueStrLeft and tonumber(valueStrLeft) > 0 then
		local valueLbLeft = GetTTFLabel(getlocal("world_war_power",{FormatNumber(valueStrLeft)}),fontSize)
		valueLbLeft:setAnchorPoint(ccp(1,1))
		leftBg:addChild(valueLbLeft)
		valueLbLeft:setPosition(ccp(startX-5,startY))

		valueSpace = valueLbLeft:getContentSize().height
	end

    if valueStrRight and tonumber(valueStrRight) > 0 then
		local str = getlocal("world_war_power",{FormatNumber(valueStrRight)})
		if self.report.islandType==G_landType_acYlbd then
			str = getlocal("ac_ylbd_lb_hurtPer",{string.format("%.2f", valueStrRight*100)})			
		end
		local valueLbRight = GetTTFLabel(str,fontSize)
		valueLbRight:setAnchorPoint(ccp(0,1))
		rightBg:addChild(valueLbRight)
		valueLbRight:setPosition(ccp(5,startY))
		if valueSpace == 0 then
			valueSpace = valueLbRight:getContentSize().height
		end
	end

	startY = startY - valueSpace - 10
	if self.showType==8 then
		if aNameStrLeft and aNameStrLeft ~= ""  then
	    	local str=getlocal("serverWarLocal_server",{GetServerNameByID(tonumber(aNameStrLeft))})
			local aNameLbLeft = GetTTFLabel(str,fontSize)
			aNameLbLeft:setAnchorPoint(ccp(1,1))
			leftBg:addChild(aNameLbLeft)
			aNameLbLeft:setPosition(ccp(startX-5,startY))
		end


	    if aNameStrRight and aNameStrRight ~= "" then
	    	local str=getlocal("serverWarLocal_server",{GetServerNameByID(tonumber(aNameStrRight))})
			local aNameLbRight = GetTTFLabel(str,fontSize)
			aNameLbRight:setAnchorPoint(ccp(0,1))
			rightBg:addChild(aNameLbRight)
			aNameLbRight:setPosition(ccp(5,startY))
		end
	else
	    if aNameStrLeft and aNameStrLeft ~= ""  then
	    	local str
	    	if self.report.grade and tonumber(aNameStrLeft) then
	    		str = getlocal("serverWarLocal_server",{""})
	    	else
	    		str = getlocal("local_war_history_alliance",{aNameStrLeft})
	    	end
			local aNameLbLeft = GetTTFLabel(str,fontSize)
			aNameLbLeft:setAnchorPoint(ccp(1,1))
			leftBg:addChild(aNameLbLeft)
			aNameLbLeft:setPosition(ccp(startX-5,startY))

			if self.report.grade and tonumber(aNameStrLeft) then
	            local serverLb = GetTTFLabel(GetServerNameByID(tonumber(aNameStrLeft)),fontSize)
				serverLb:setAnchorPoint(ccp(1,1))
				leftBg:addChild(serverLb)
				serverLb:setPosition(ccp(startX-5,startY - aNameLbLeft:getContentSize().height - 5))
			end
		end


	    if aNameStrRight and aNameStrRight ~= "" then
	    	local str
	    	if (isInvader == true or self.report.grade) and tonumber(aNameStrRight) then
	    		str = getlocal("serverWarLocal_server",{""})
	    	else
	    		str = getlocal("local_war_history_alliance",{aNameStrRight})
	    	end
			local aNameLbRight = GetTTFLabel(str,fontSize)
			aNameLbRight:setAnchorPoint(ccp(0,1))
			rightBg:addChild(aNameLbRight)
			aNameLbRight:setPosition(ccp(5,startY))

			if (isInvader == true or self.report.grade) and tonumber(aNameStrRight) then
	            local serverLb = GetTTFLabel(GetServerNameByID(tonumber(aNameStrRight)),fontSize)
				serverLb:setAnchorPoint(ccp(0,1))
				rightBg:addChild(serverLb)
				serverLb:setPosition(ccp(5,startY - aNameLbRight:getContentSize().height - 5))
			end
		end
	end

    local spSize = 90
    local showDefault = true
    if picLeft then
    	if type(picLeft) == "table" and picLeft[1] and picLeft[1] ~= "" then
    		-- local photoSp = playerVoApi:getPlayerPhotoSpById(picLeft[1])
    		local photoSp = playerVoApi:getPlayerPhotoSpGroup(picLeft[1],{picLeft[2],picLeft[3]},nil,nil,nil,"playerPhoto_defaultBox.png")
			local typeScale=spSize/photoSp:getContentSize().width
			photoSp:setAnchorPoint(ccp(0.5,0.5))
			photoSp:setPosition(ccp(60,leftBg:getContentSize().height/2+10))
	        photoSp:setScale(typeScale)
	        leftBg:addChild(photoSp,1)
			-- local posTbLeft = {ccp(photoSp:getPositionX(),photoSp:getPositionY()),ccp(photoSp:getPositionX() - photoSp:getContentSize().width * typeScale * 0.5,photoSp:getPositionY() + photoSp:getContentSize().height * typeScale * 0.5)}
			-- playerVoApi:createPhotoOthers({picLeft[2],picLeft[3]},posTbLeft,spSize+10,2,leftBg,"playerPhoto_defaultBox.png")
		    showDefault = false
		end
	end

	if showDefault == true then
        local defaultSp = CCSprite:createWithSpriteFrameName("playerPhoto_defaultBox.png")
		local typeScale=spSize/defaultSp:getContentSize().width
		defaultSp:setAnchorPoint(ccp(0.5,0.5))
		defaultSp:setPosition(ccp(60,leftBg:getContentSize().height/2+10))
        defaultSp:setScale(typeScale)
        leftBg:addChild(defaultSp,1)
	end

    if picRight then
    	if type(picRight) == "table" and picRight[1] and picRight[1] ~= "" then
    		-- local photoSp = playerVoApi:getPlayerPhotoSpById(picRight[1])--新版人物头像
    		local photoSp = playerVoApi:getPlayerPhotoSpGroup(picRight[1],{picRight[2],picRight[3]},nil,nil,nil,"playerPhoto_defaultBox.png")
			local typeScale=spSize/photoSp:getContentSize().width
			photoSp:setAnchorPoint(ccp(0.5,0.5))
			photoSp:setPosition(ccp(rightBg:getContentSize().width - 60,rightBg:getContentSize().height/2+10))
	        photoSp:setScale(typeScale)
	        rightBg:addChild(photoSp,1)

			-- local posTbRight = {ccp(photoSp:getPositionX(),photoSp:getPositionY()),ccp(photoSp:getPositionX() - photoSp:getContentSize().width * typeScale * 0.5,photoSp:getPositionY() + photoSp:getContentSize().height * typeScale * 0.5)}
			-- playerVoApi:createPhotoOthers({picRight[2],picRight[3]},posTbRight,spSize+10,2,rightBg,"playerPhoto_defaultBox.png")
		elseif type(picRight) == "string" and picRight ~= "" then
			local photoSp = CCSprite:createWithSpriteFrameName(picRight)
			local typeScale=spSize/photoSp:getContentSize().width
			photoSp:setAnchorPoint(ccp(0.5,0.5))
			photoSp:setPosition(ccp(rightBg:getContentSize().width - 60,rightBg:getContentSize().height/2+10))
	        photoSp:setScale(typeScale)
	        rightBg:addChild(photoSp,1)
	    elseif self.report.islandType==G_landType_alienMoster then -- 异星怪兽
	    	spriteController:addPlist("public/alienMonster/alienMonsterImage.plist")
			spriteController:addTexture("public/alienMonster/alienMonsterImage.pvr.ccz")
			self.addMonsterPlistFlag = true
	    	local photoSp = CCSprite:createWithSpriteFrameName(alienMonsterVoApi:getMonsterPic({name=self.report.defender.name},2))
			photoSp:setAnchorPoint(ccp(0.5,0.5))
			photoSp:setPosition(rightBg:getContentSize().width - 60,rightBg:getContentSize().height/2+10)
	        photoSp:setScale((spSize-12)/photoSp:getContentSize().width)
	        rightBg:addChild(photoSp,2)

			local defaultSp = CCSprite:createWithSpriteFrameName("playerPhoto_defaultBox.png")
			defaultSp:setAnchorPoint(ccp(0.5,0.5))
			defaultSp:setPosition(rightBg:getContentSize().width - 60,rightBg:getContentSize().height/2+10)
			defaultSp:setScale(spSize/defaultSp:getContentSize().width)
			rightBg:addChild(defaultSp,1)
		elseif self.report.islandType == G_landType_omegaTeam then -- 欧米伽小队头像
			local omegaBoss = self.report.omegaBoss
			
			local bType = omegaBoss.bType
			local photoSp = CCSprite:createWithSpriteFrameName(omegaTeamVoApi:getBossIconPic(bType))
			photoSp:setAnchorPoint(ccp(0.5,0.5))
			photoSp:setPosition(rightBg:getContentSize().width - 60,rightBg:getContentSize().height/2+10)
	        photoSp:setScale((spSize-12)/photoSp:getContentSize().width)
	        rightBg:addChild(photoSp,2)
	    elseif self.report.islandType==G_landType_infoStation_t1 then
	    	local defaultSp = CCSprite:createWithSpriteFrameName("infoStation_map1.png")
			defaultSp:setAnchorPoint(ccp(0.5,0.5))
			defaultSp:setPosition(rightBg:getContentSize().width - 60,rightBg:getContentSize().height/2+10)
			defaultSp:setScale(spSize/defaultSp:getContentSize().width)
			rightBg:addChild(defaultSp,1)
	    elseif self.report.islandType==G_landType_infoStation_t2 then
	    	local defaultSp = CCSprite:createWithSpriteFrameName("infoStation_map2.png")
			defaultSp:setAnchorPoint(ccp(0.5,0.5))
			defaultSp:setPosition(rightBg:getContentSize().width - 60,rightBg:getContentSize().height/2+10)
			defaultSp:setScale(spSize/defaultSp:getContentSize().width)
			rightBg:addChild(defaultSp,1)
	    elseif self.report.islandType==G_landType_infoStation_t3 then
	    	local defaultSp = armyGatherVoApi:getLandSp(self.report.islandType)
			defaultSp:setAnchorPoint(ccp(0.5,0.5))
			defaultSp:setPosition(rightBg:getContentSize().width - 60,rightBg:getContentSize().height/2+10)
			defaultSp:setScale((spSize+30)/defaultSp:getContentSize().width)
			rightBg:addChild(defaultSp,1)
		elseif self.report.islandType==G_landType_infoStation_t4 then
			local defaultSp = CCSprite:createWithSpriteFrameName("infoStation_map5.png")
			defaultSp:setAnchorPoint(ccp(0.5,0.5))
			defaultSp:setPosition(rightBg:getContentSize().width - 60,rightBg:getContentSize().height/2+10)
			defaultSp:setScale(spSize/defaultSp:getContentSize().width)
			rightBg:addChild(defaultSp,1)
		elseif self.report.islandType==G_landType_acYlc_t1 then
	    	local defaultSp = CCSprite:createWithSpriteFrameName("acYlc_report1.png")
			defaultSp:setAnchorPoint(ccp(0.5,0.5))
			defaultSp:setPosition(rightBg:getContentSize().width - 60,rightBg:getContentSize().height/2+10)
			defaultSp:setScale((spSize)/defaultSp:getContentSize().width)
			rightBg:addChild(defaultSp,1)
		elseif self.report.islandType==G_landType_acYlc_t3 then
	    	local defaultSp = CCSprite:createWithSpriteFrameName("acYlc_report3.png")
			defaultSp:setAnchorPoint(ccp(0.5,0.5))
			defaultSp:setPosition(rightBg:getContentSize().width - 60,rightBg:getContentSize().height/2+10)
			defaultSp:setScale((spSize)/defaultSp:getContentSize().width)
			rightBg:addChild(defaultSp,1)
		elseif self.report.islandType==G_landType_acYlbd then
			local q = self.report.ylbdMonster.q
	    	local defaultSp = CCSprite:createWithSpriteFrameName("ac_ylbd_otherBoss"..q..".png")
			defaultSp:setAnchorPoint(ccp(0.5,0.5))
			defaultSp:setPosition(rightBg:getContentSize().width - 60,rightBg:getContentSize().height/2+10)
			defaultSp:setScale((spSize)/defaultSp:getContentSize().width)
			rightBg:addChild(defaultSp,1)
		elseif self.report.islandType==G_landType_YbtzMonster then
			local mInfo = Split(self.report.defender.id, "-") -- 难度-等级
			local mGrade,mLv = mInfo[1], mInfo[2]
			local iconPic = ybtzVoApi:getMonsterPic()

			local defaultSp = G_addSp(rightBg, ccp(rightBg:getContentSize().width - 60,rightBg:getContentSize().height/2+10), iconPic, {childNum=1, anchorCcp=ccp(0.5,0.5), noTouch=true})
			defaultSp:setScale((spSize)/defaultSp:getContentSize().width)
		elseif self.report.islandType==G_landType_YbtzBoss then
			local bGrade = self.report.defender.id or 1
			local iconPic = ybtzVoApi:getBossPic()
			local defaultSp = G_addSp(rightBg, ccp(rightBg:getContentSize().width - 60,rightBg:getContentSize().height/2+10), iconPic, {childNum=1, anchorCcp=ccp(0.5,0.5), noTouch=true})
			defaultSp:setScale((spSize)/defaultSp:getContentSize().width)
		end
	end
    
    if vipLeft and tonumber(vipLeft) > 0 then
	    local vipIconLeft = CCSprite:createWithSpriteFrameName("chatVip"..vipLeft..".png")
		vipIconLeft:setAnchorPoint(ccp(1,0))
		vipIconLeft:setPosition(ccp(60+spSize/2,leftBg:getContentSize().height/2 + 10 -spSize/2))
		leftBg:addChild(vipIconLeft,4)
	end

    if vipRight and tonumber(vipRight) > 0 then
		local vipIconRight = CCSprite:createWithSpriteFrameName("chatVip"..vipRight..".png")
		vipIconRight:setAnchorPoint(ccp(1,0))
		vipIconRight:setPosition(ccp(rightBg:getContentSize().width-60 + spSize/2,rightBg:getContentSize().height/2+10-spSize/2))
		rightBg:addChild(vipIconRight,4)
	end

	if placeLeft and placeLeft.x and placeLeft.y then
		local placeLbLeft = GetTTFLabel(getlocal("collect_scene_loc",{placeLeft.x,placeLeft.y}),fontSize)
		placeLbLeft:setAnchorPoint(ccp(0.5,1))
		placeLbLeft:setPosition(ccp(60,leftBg:getContentSize().height/2 + 10 - spSize/2 - 5))
		leftBg:addChild(placeLbLeft)
	end
    
    if placeRight and placeRight.x and placeRight.y then
		local placeLbRight = GetTTFLabel(getlocal("collect_scene_loc",{placeRight.x,placeRight.y}),fontSize)
		placeLbRight:setAnchorPoint(ccp(0.5,1))
		placeLbRight:setPosition(ccp(rightBg:getContentSize().width-60,rightBg:getContentSize().height/2 + 10 - spSize/2 - 5))
		rightBg:addChild(placeLbRight)
	end

    blackBg:setAnchorPoint(ccp(0,0))
	blackBg:setPosition(ccp(0,0))
    cell:addChild(blackBg,1)
end
 
--rewardIsLost 奖励是不是损失的
function reportBaseShow:showReportInfo2(cell,cellHight,showReward,rewardIsLost)
	local boomGet = 0--获得的繁荣度
	local medalGet = 0--获得的军功
	local resourceGet = {}--获得的资源
	local rewardGet = {}--获得的其他奖励

	local cellWidth = self:showReportInfoTitle(cell,getlocal("report_optimize_rewardTitle"),cellHight)

    local startY = cellHight - 50 - 25

  --   if self.showType==8 then
		-- startY = cellHight - 100
  --   	local rd=FormatItem(resourceFightCfg.showRewardList[1].r)[1]
  --   	-- rd.num=resourcesWarVoApi:getCurSyNum(st, lt, et, mapIdx, cellIdx)
  --   	if rd and self.report.isVictory==1 then
  --   		local rdTb=FormatItem(self.report.rewards)
  --   		if rdTb and rdTb[1] then
  --   			G_addItem(cell, nil, ccp(cellWidth*0.5, startY), 60, rdTb[1], {anchorCcp=ccp(0.5,0.5), touchNum=2, isShowNum=true})
  --   		else
  --   			G_addLb(cell, ccp(cellWidth*0.5, startY), getlocal("resourceWar_lb39"), 22, {anchorCcp=ccp(0.5,0.5)})
  --   		end
  --   	else
  --   		G_addLb(cell, ccp(cellWidth*0.5, startY), getlocal("resourceWar_lb39"), 22, {anchorCcp=ccp(0.5,0.5)})
  --   	end
  --   	return
  --   end

    local fontSize = G_getLS(24,20)
    local boomLb = GetTTFLabel(getlocal("player_boom_info",{""}),fontSize)
    boomLb:setAnchorPoint(ccp(1,0.5))
    boomLb:setPosition(ccp(150,startY))
    cell:addChild(boomLb)
    boomLb:setColor(G_ColorGreen)

    local boomValueLb = GetTTFLabel(FormatNumber(boomGet),fontSize)
    boomValueLb:setAnchorPoint(ccp(0,0.5))
    boomValueLb:setPosition(ccp(155,startY))
    cell:addChild(boomValueLb)
    
    if boomGet > 0 then
	    boomValueLb:setColor(G_ColorGreenLine)
	elseif boomGet < 0 then
		boomValueLb:setColor(G_ColorRed)
    end

    local medalLb = GetTTFLabel(getlocal("alliance_medals")..":",fontSize)
    medalLb:setAnchorPoint(ccp(1,0.5))
    medalLb:setPosition(ccp(cellWidth-150,startY))
    cell:addChild(medalLb)
    medalLb:setColor(G_ColorGreen)

    local medalValueLb = GetTTFLabel(FormatNumber(medalGet),fontSize)
    medalValueLb:setAnchorPoint(ccp(0,0.5))
    medalValueLb:setPosition(ccp(cellWidth-145,startY))
    cell:addChild(medalValueLb)
    if medalGet > 0 then
	    medalValueLb:setColor(G_ColorGreenLine)
	elseif medalGet < 0 then
		medalValueLb:setColor(G_ColorRed)
    end

    startY = startY - 25

    local lineSp=CCSprite:createWithSpriteFrameName("battle_result_line.png")
	lineSp:setScale((cellWidth-45)/lineSp:getContentSize().width)
	lineSp:setPosition(ccp(cellWidth/2,startY))
	cell:addChild(lineSp)

	startY = startY - 25
	--稀土,钢铁,铝,钛,石油
	local resourcePic = {{"resource_gold.png","gold"},{"resource_r1.png","r1"},{"resource_r2.png","r2"},{"resource_r3.png","r3"},{"resource_r4.png","r4"}}
    local len = SizeOfTable(resourcePic)
    local singW = math.floor((cellWidth - 10)/len)
    local startX
    local value
	for i=1,len do
		startX = 5 + (i-1) * singW + 17
		local resSp = CCSprite:createWithSpriteFrameName(resourcePic[i][1])
		resSp:setPosition(ccp(startX,startY))
		cell:addChild(resSp)
        
        value = resourceGet[resourcePic[i][2]]
        if value == nil then
        	value = 0
        end
		local resLb = GetTTFLabel(FormatNumber(value),18)
		resLb:setAnchorPoint(ccp(0,0.5))
		resLb:setPosition(ccp(startX+17,startY))
		cell:addChild(resLb)
		if value > 0 then
		    resLb:setColor(G_ColorGreenLine)
		elseif value < 0 then
			resLb:setColor(G_ColorRed)
	    end
	end

	if showReward then
	    local hnum = math.ceil((SizeOfTable(showReward))/5)
		local sizeLb = hnum*150
		local iSize=75
	    local i = 1
	    local width,height    
		-- 显示奖励
		for k,v in pairs(showReward) do
			width = 20+((i-1)%5)*120
			height = sizeLb-(math.ceil(i/5))*150+150 - iSize - 10
			-- 图标
			local iconSp = G_getItemIcon(v,iSize)
			iconSp:setAnchorPoint(ccp(0,0))
			iconSp:setPosition(ccp(width,height))
			cell:addChild(iconSp)
			-- 名字
			if v.name then
				local nameLb = GetTTFLabelWrap(v.name,fontSize,CCSizeMake(120,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
				nameLb:setAnchorPoint(ccp(0.5,1))
		        nameLb:setPosition(ccp(width+iSize/2,height-5))
				cell:addChild(nameLb)
			end
			-- 数量
			if v.num then
				local addOrDe = "+"
				if rewardIsLost == true then
				    addOrDe = "-"
				end 
				local numLb = GetTTFLabel(addOrDe..v.num,fontSize)
				numLb:setAnchorPoint(ccp(1,0))
		        numLb:setPosition(ccp(width+iSize,height))
				cell:addChild(numLb,1)
			end
			i = i + 1
		end
	end
end

--战损对比
function reportBaseShow:showReportInfo3(cell,cellHight)
	local myShip,enemyShip = reportVoApi:getReportShipData(self.report.dmginfo,self.isAttacker)
    if myShip and enemyShip then--需要新的数据格式
    	local function nilFunc( ... )
			-- body
		end
		local bottomHeight,shipLossLb = 0,nil
		local shipLossStr
		if self.showType then
			if self.showType == 1 then
				if self.report and self.report.islandType then
					local islandType = self.report.islandType
					if islandType and islandType ==7 then--海盗
						shipLossStr = getlocal("report_shipLossDes2")
					elseif islandType and islandType == 9 then -- 海域战争
						shipLossStr = getlocal("report_shipLossDes5")
					elseif islandType and islandType == 10 then -- 联合军演
						shipLossStr = getlocal("unionDrill_repairText")
					elseif islandType and islandType == 100 then--入侵军
					elseif islandType and (islandType == G_landType_omegaTeam or islandType == G_landType_acYlbd or islandType == G_landType_YbtzMonster or islandType == G_landType_YbtzBoss) then -- 欧米伽小队 || 银龙部队 || 佣兵挑战
						shipLossStr = getlocal("report_shipLossDes4")
					elseif islandType and islandType == 101 then -- 异星怪兽
						shipLossStr = getlocal("report_shipLossAlienMonster",{alienMonsterVoApi:getConfig()["battleDamage"]*100})
					elseif armyGatherVoApi:checkCanGather(islandType) then
						shipLossStr = armyGatherVoApi:getTroopLossStr(islandType)
					elseif infoStationCfg and islandType and (islandType == G_landType_infoStation_t1 or islandType == G_landType_infoStation_t2 or islandType == G_landType_infoStation_t4) then
						shipLossStr = getlocal("report_shipLossDes6",{infoStationCfg.injuryRateP*100, infoStationCfg.deadRateP*100})
					else--城市战/矿点战/将领试炼
						local repair = 80
						local death = 20
						if self.report.bdrate then
							if self.isAttacker then
								if self.report.bdrate[1] and self.report.bdrate[1] ~= -1 then
									repair = self.report.bdrate[1] * 100 
								end
							else
								if self.report.bdrate[2] and self.report.bdrate[2] ~= -1 then
									repair = self.report.bdrate[2] * 100
								end
							end
                            death = 100 - repair
						end
		                shipLossStr = getlocal("report_shipLossDes1",{repair.."%%",death.."%%"})
						if self.report.zjgxS20LoseRate and self.report.zjgxS20LoseRate > 0 then -- 死斗技能的死兵比例（自己的）
							shipLossStr = getlocal("report_shipLossDes7", {self.report.zjgxS20LoseRate*100})
						end
					end
				end
			elseif self.showType == 2 or self.showType == 4 or self.showType == 5 then--军演/异星武器掠夺/异星武器护航
	            shipLossStr = getlocal("report_shipLossDes4")
	        elseif self.showType == 3 then--远征
	        	shipLossStr = getlocal("report_shipLossDes3")
			end
		end
        if shipLossStr then
		    shipLossLb=GetTTFLabelWrap(shipLossStr,G_t15,CCSizeMake(G_VisibleSizeWidth - 30,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
			bottomHeight = shipLossLb:getContentSize().height + 40
    	end
    	local cellWidth,leftBg,rightBg = self:showReportInfoTitle(cell,getlocal("report_optimize_shipDestoryTitle"),cellHight,true,nil,nil,nil,bottomHeight + (self.armyGatherDmgHeight or 0))
        local fontSize = 18
        local myBoatSkin,enemyBoatSkin = reportVoApi:getBoatSkinData(self.report,self.isAttacker)
		local myFleetStar,enemyFleetStar = reportVoApi:getEliteShipFleetStarData(self.report,self.isAttacker)
		for i=1,6 do
			local wSpace=self.iconSpace
			local hSpace=self.iconSpace
			
			local posX=leftBg:getContentSize().width/2+self.fleetIconHeight/2+wSpace/2-math.floor((i-1)/3)*(self.fleetIconHeight+wSpace)
			local posY=leftBg:getContentSize().height-self.fleetIconHeight/2-((i-1)%3)*(self.fleetIconHeight+hSpace) - 10
			
			local mHid=nil
			local mTotal=nil
			local mLost=nil
			if myShip and myShip[i] and myShip[i] ~= "" then
				local myShipArr=Split(myShip[i],"-")
				mHid=myShipArr[1]
				mTotal=myShipArr[2]
				mLost=myShipArr[3]
			end
			if mHid then
				mHid = tonumber(RemoveFirstChar(mHid))
				local myIcon = tankVoApi:getFleetPicSp(mHid,nil,4,myFleetStar[i],myBoatSkin["a"..mHid],true)
				if myIcon then
					myIcon:setScale(90/myIcon:getContentSize().width)
					myIcon:setPosition(ccp(posX,posY))
					leftBg:addChild(myIcon,2)
					boatSkinVoApi:showSkinFlagInFleetIcon(mHid,myIcon,myBoatSkin["a"..mHid],true)

					local totalLb = GetTTFLabel(mTotal,fontSize)
					totalLb:setAnchorPoint(ccp(0.5,0.5))
					totalLb:setPosition(ccp(posX,posY - 90/2 - hSpace/2))
					leftBg:addChild(totalLb,3)

					local lostLb = GetTTFLabel("-"..mLost,fontSize)
                    local lostBg = LuaCCScale9Sprite:createWithSpriteFrameName("report_numBg.png",CCRect(3,3,1,1),nilFunc)
				    lostBg:setContentSize(CCSizeMake(lostLb:getContentSize().width + 8,lostLb:getContentSize().height + 8))
					lostBg:setAnchorPoint(ccp(1,0))
					lostBg:setPosition(myIcon:getPositionX()+myIcon:getContentSize().width*myIcon:getScale()/2,myIcon:getPositionY()-myIcon:getContentSize().height*myIcon:getScale()/2)
					leftBg:addChild(lostBg,4)

					lostBg:addChild(lostLb)
					lostLb:setPosition(getCenterPoint(lostBg))
					lostLb:setColor(G_ColorRed)
				end
			else
				local emptyIcon = CCSprite:createWithSpriteFrameName("BgEmptyTank.png")
				if emptyIcon then
					emptyIcon:setScale(self.fleetIconHeight/emptyIcon:getContentSize().width)
					emptyIcon:setPosition(ccp(posX,posY))
					emptyIcon:setScale(90/emptyIcon:getContentSize().width)
					leftBg:addChild(emptyIcon,2)
				end
			end

			if self.report.islandType ~= G_landType_YbtzBoss then
				if self.report.gatherDamageId then

					local gatherBossSp = armyGatherVoApi:getLandSp(self.report.islandType)
					gatherBossSp:setAnchorPoint(ccp(0.5,0.5))
					gatherBossSp:setPosition(rightBg:getContentSize().width/2,rightBg:getContentSize().height/2)
					gatherBossSp:setScale((230)/gatherBossSp:getContentSize().width)
					rightBg:addChild(gatherBossSp,1)
	
				else
					local eHid=nil
					local eTotal=nil
					local eLost=nil
					if enemyShip and enemyShip[i] and enemyShip[i] ~= "" then
						local enemyShipArr=Split(enemyShip[i],"-")
						eHid=enemyShipArr[1]
						eTotal=enemyShipArr[2]
						eLost=enemyShipArr[3]
					end
					if eHid then
						eHid = tonumber(RemoveFirstChar(eHid))
						posX=rightBg:getContentSize().width/2+self.fleetIconHeight/2+wSpace/2-math.floor((i-1)/3)*(self.fleetIconHeight+wSpace)
						local enemyIcon
						if self.report.islandType==G_landType_alienMoster then --异星怪兽
							enemyIcon=CCSprite:createWithSpriteFrameName(alienMonsterVoApi:getFleetMonsterPic(eHid))
							
							local enemyIconBg = CCSprite:createWithSpriteFrameName("blueBg.png")
							enemyIconBg:setScale(90/enemyIconBg:getContentSize().width)
							enemyIconBg:setPosition(ccp(posX,posY))
							rightBg:addChild(enemyIconBg,1)
						elseif self.report.islandType==G_landType_YbtzMonster then
							local tType = tankCfg[eHid].type
							local mIconStr = "ybtz_mIcon"..tType..".png"
							enemyIcon=CCSprite:createWithSpriteFrameName(mIconStr)
							local bgStr = tankCfg[eHid].iconBg or "blueBg.png"
							local iconBg = G_addSp(rightBg, ccp(posX+5,posY), bgStr, {scale=0.9, noTouch=true, anchorCcp=ccp(0.5,0.5)})
						else
							enemyIcon=tankVoApi:getFleetPicSp(eHid,nil,4,enemyFleetStar[i],enemyBoatSkin["a"..eHid],true)
						end
	
						if enemyIcon then
							enemyIcon:setScale(90/enemyIcon:getContentSize().width)
							enemyIcon:setPosition(ccp(posX,posY))
							rightBg:addChild(enemyIcon,2)
	
							local totalLb = GetTTFLabel(eTotal,fontSize)
							totalLb:setAnchorPoint(ccp(0.5,0.5))
							totalLb:setPosition(ccp(posX,posY - 90/2 - hSpace/2))
							rightBg:addChild(totalLb,3)
	
							local lostLb = GetTTFLabel("-"..eLost,fontSize)
							local lostBg = LuaCCScale9Sprite:createWithSpriteFrameName("report_numBg.png",CCRect(3,3,1,1),nilFunc)
							lostBg:setContentSize(CCSizeMake(lostLb:getContentSize().width + 8,lostLb:getContentSize().height + 8))
							lostBg:setAnchorPoint(ccp(1,0))
							lostBg:setPosition(enemyIcon:getPositionX()+enemyIcon:getContentSize().width*enemyIcon:getScale()/2,enemyIcon:getPositionY()-enemyIcon:getContentSize().height*enemyIcon:getScale()/2)
							rightBg:addChild(lostBg,4)
							
							lostBg:addChild(lostLb)
							lostLb:setPosition(getCenterPoint(lostBg))
							lostLb:setColor(G_ColorRed)
						end
					else
						local emptyIcon = CCSprite:createWithSpriteFrameName("BgEmptyTank.png")
						if emptyIcon then
							emptyIcon:setScale(self.fleetIconHeight/emptyIcon:getContentSize().width)
							emptyIcon:setPosition(ccp(posX,posY))
							emptyIcon:setScale(90/emptyIcon:getContentSize().width)
							rightBg:addChild(emptyIcon,2)
						end
					end
				end
			end
		end
		if self.report.islandType == G_landType_YbtzBoss then
			local bossSp = CCSprite:createWithSpriteFrameName("ybtz_boss.png")
			bossSp:setAnchorPoint(ccp(0.5,0.5))
			bossSp:setPosition(rightBg:getContentSize().width/2,rightBg:getContentSize().height/2)
			bossSp:setScale((260)/bossSp:getContentSize().width)
			rightBg:addChild(bossSp,1)

			-- 伤害值
			local hurtValueStr = "" 
			if self.report.report.diehp then
				hurtValueStr = getlocal("ac_wxtm_lb13", {FormatNumber(self.report.report.diehp)})
			end
			
			G_addWrapLb(rightBg, ccp(G_getW(rightBg)/2, G_getH(rightBg)/2-150), hurtValueStr, G_getLS(20, 18), G_getW(rightBg)-20, {anchorCcp=ccp(0.5, 0.5), lbType="center", childNum=2})
		end
        if bottomHeight > 0 and shipLossLb then
            local function tipTouch()
		        local sd=smallDialog:new()
		        local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,{" ",getlocal("report_shipLossTip")," "},25)
		        sceneGame:addChild(dialogLayer,self.layerNum+1)
		        dialogLayer:setPosition(ccp(0,0))
		    end
		    local tipItem = GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",tipTouch,11,nil,nil)
		    tipItem:setAnchorPoint(ccp(0,0))
		    local spScale=0.7
		    tipItem:setPosition(cellWidth-tipItem:getContentSize().width/2*spScale+5,cellHight-50-tipItem:getContentSize().height/2*spScale)
		    tipItem:setScale(spScale)
		    local tipMenu = CCMenu:createWithItem(tipItem)
		    tipMenu:setPosition(0,0)
		    tipMenu:setTouchPriority(-(self.layerNum-1)*20-3)
		    cell:addChild(tipMenu,5)

			local bottomLine=CCSprite:createWithSpriteFrameName("battle_result_line.png")
		    cell:addChild(bottomLine)
		    bottomLine:setAnchorPoint(ccp(0.5,0.5))
		    bottomLine:setPosition(ccp(cellWidth/2,bottomHeight))
		    bottomLine:setScale((cellWidth-20)/bottomLine:getContentSize().width)

	        
		    shipLossLb:setAnchorPoint(ccp(0.5,0.5))
		    shipLossLb:setPosition(ccp(cellWidth/2,bottomHeight/2))
		    cell:addChild(shipLossLb)

		    if self.armyGatherDmgHeight then
		    	local function showOtherDamageHandler()
			    	if G_checkClickEnable()==false then
			            do return end
			        else
			            base.setWaitTime=G_getCurDeviceMillTime()
			        end
			        PlayEffect(audioCfg.mouseClick)
			        print("**************",self.report.gatherDamageId)
			        armyGatherVoApi:showOtherDamageDialog(self.layerNum+1,self.report.gatherDamageId)
			    end
			    local showOtherItem=GetButtonItem6("newUI_btn1.png",showOtherDamageHandler,getlocal("armyGather_otherDamage"),G_getLS(20,16))
	            showOtherItem:setAnchorPoint(ccp(0.5,0.5))
	            showOtherItem:setPosition(cellWidth/4,bottomHeight+40)
	            tipMenu:addChild(showOtherItem)
			end
		end
	end
end

--养成对比
function reportBaseShow:showReportInfo4(cell,cellHight)
	local scoreTb,maxScore = {},0
    local titleTb = {}
    if self.report.hero then
	    --heroScoreTb[1]--我方将领强度   heroScoreTb[2]--敌方将领强度
	    local heroTb,heroScoreTb = reportVoApi:getReportHeroData(self.report.hero,self.isAttacker)
	    table.insert(scoreTb,heroScoreTb)
	    table.insert(titleTb,getlocal("report_hero_score"))
	    maxScore = math.max(heroScoreTb[1],heroScoreTb[2])
    end
    if self.report.accessory then
	    --accessoryScoreTb[1]--我方配件强度  [2]--敌方配件强度
		local accessoryTab,accessoryScoreTb = reportVoApi:getReportAccessoryData(self.report.accessory,self.isAttacker)
	    table.insert(scoreTb,accessoryScoreTb)
	    table.insert(titleTb,getlocal("report_optimize_accessory_score"))
	    maxScore = math.max(maxScore,math.max(accessoryScoreTb[1],accessoryScoreTb[2]))
	end
	if self.report.armor and base.armor == 1 then
	    ----armorScoreTb[1] --我方海兵方阵强度  [2] --敌方海兵方阵强度
	    local armorTab,armorScoreTb = reportVoApi:getReportArmorData(self.report.armor,self.isAttacker)
	    table.insert(scoreTb,armorScoreTb)
	    table.insert(titleTb,getlocal("report_optimize_armorStrong"))
	    maxScore = math.max(maxScore,math.max(armorScoreTb[1],armorScoreTb[2]))
	end
    if self.report.superEquip then
	    local myEquip,enemyEquip = reportVoApi:getReportSuperEquipData(self.report.superEquip,self.isAttacker)
		local myEquipStrong = 0--我方超级装备强度
		local enemyEquipStrong = 0--敌方超级装备强度

		if myEquip then
			local myEquipArr = Split(myEquip,"-")
			if myEquipArr and SizeOfTable(myEquipArr) > 1 then
				local attUp,strong,posTb = superEquipVoApi:getAttAndStrongAndSkillForReport(myEquipArr)
                myEquipStrong = strong
			else
		        local myEquipCfg = superEquipVoApi:getEquipCfgById(myEquip)
		        if myEquipCfg then
			        myEquipStrong=myEquipCfg.qiangdu
			    end
		    end
		end

		if enemyEquip then
			local enemyEquipArr = Split(enemyEquip,"-")
			if enemyEquipArr and SizeOfTable(enemyEquipArr) > 1 then
				local attUp,strong,posTb = superEquipVoApi:getAttAndStrongAndSkillForReport(enemyEquipArr)
				enemyEquipStrong = strong
			else
		        local enemyEquipCfg = superEquipVoApi:getEquipCfgById(enemyEquip)
		        if enemyEquipCfg then
			        enemyEquipStrong=enemyEquipCfg.qiangdu
			    end
		    end
		end

		table.insert(scoreTb,{myEquipStrong,enemyEquipStrong})
		table.insert(titleTb,getlocal("report_optimize_superWStrong"))
	    maxScore = math.max(maxScore,math.max(myEquipStrong,enemyEquipStrong))
	end
    if self.report.alienWeapon and base.alienWeaponSwitch == 1 then
	    --alienWeaponScoreTb[1] --我方异星武器强度  [2] --敌方异星武器强度
		local alienWeaponTb,alienWeaponScoreTb = reportVoApi:getReportAlienWeaponData(self.report.alienWeapon,self.isAttacker)
	    table.insert(scoreTb,alienWeaponScoreTb)
	    table.insert(titleTb,getlocal("report_optimize_alienWStrong"))
	    maxScore = math.max(maxScore,math.max(alienWeaponScoreTb[1],alienWeaponScoreTb[2]))
    end
   	if self.report.plane and base.plane == 1 then
   		local planeTb,planeScoreTb = reportVoApi:getReportPlaneData(self.report.plane,self.isAttacker)
	    table.insert(scoreTb,planeScoreTb)
	    table.insert(titleTb,getlocal("report_optimize_planeStrong"))
	    maxScore = math.max(maxScore,math.max(planeScoreTb[1],planeScoreTb[2]))
   	end

   	if base.plane == 1 and base.plane2 == 1 and self.report.report and self.report.report.d and self.report.report.d.guozai then
   		local planeTb,planeScoreTb = reportVoApi:getReportPlaneOlData(self.report.report.d.guozai,self.isAttacker)
	    table.insert(scoreTb,planeScoreTb)
	    table.insert(titleTb,getlocal("report_optimize_planeOlStrong"))
	    maxScore = math.max(maxScore,math.max(planeScoreTb[1],planeScoreTb[2]))
   	end

   	if base.tenderSwitch == 1 then
   		local tenderScoreTb = tenderVoApi:getTenderScoreByData(self.report.report)
   		local tenderScoreTb2=reportVoApi:getReportTenderScoreData(tenderScoreTb,self.isAttacker)
	    table.insert(scoreTb,tenderScoreTb2)
	    table.insert(titleTb,getlocal("tender_report_optimize_Strong"))
	    maxScore = math.max(maxScore,math.max(tenderScoreTb2[1],tenderScoreTb2[2]))
   	end

   	if base.medalSwitch == 1 and self.report.badge then
        local myMedal,enemyMedal = reportVoApi:getReportMedalData(self.report.badge,self.isAttacker)
	    local myStrong = 0--我方徽章强度
		local enemyStrong = 0--敌方徽章强度
		if myMedal then
			myStrong = medalVoApi:getMedalStrongByMedalTb(myMedal)
		end
		if enemyMedal then
			enemyStrong = medalVoApi:getMedalStrongByMedalTb(enemyMedal)
		end

	    table.insert(scoreTb,{myStrong,enemyStrong})
	    table.insert(titleTb,getlocal("medal_system"))
	    maxScore = math.max(maxScore,math.max(myStrong,enemyStrong))
   	end
   	if base.tacticalSwitch == 1 and self.report.report and self.report.report.d and self.report.report.d.com then
   		local tacticalTmp
		if self.report.report and self.report.report.d and self.report.report.d.com then
			tacticalTmp = tacticalVoApi:formatBattleTactical(self.report.report.d.com)
		end
        local myTactical,enemyTactical = reportVoApi:getReportTacticalData(tacticalTmp,self.isAttacker)
		local myScore=0--我方战术组件强度
		if myTactical then
			myScore=tacticalVoApi:getStrongTotal(myTactical)
		end
		local enemyScore=0--敌方战术组件强度
		if enemyTactical then
			enemyScore=tacticalVoApi:getStrongTotal(enemyTactical)
		end

	    table.insert(scoreTb,{myScore,enemyScore})
	    table.insert(titleTb,getlocal("tactical_report_optimize_Strong"))
	    maxScore = math.max(maxScore,math.max(myScore,enemyScore))
   	end

   	if base.zjtz == 1 and self.report.report and self.report.report.d and self.report.report.d.fdq then
   		local myTactical,enemyTactical = reportVoApi:getReportZJTZData(self.report.report.d.fdq,self.isAttacker)
		local myScore=myTactical[2]--我方战术组件强度
		local enemyScore=enemyTactical[2]--敌方战术组件强度

	    table.insert(scoreTb,{myScore,enemyScore})
	    table.insert(titleTb,getlocal("zjtz_report_optimize_Strong"))
	    maxScore = math.max(maxScore,math.max(myScore,enemyScore))
   	end

   	if base.alienArmsSwitch == 1 and self.report.report and self.report.report.d and self.report.report.d.aastren then
   		local alienArmsData = (self.report.report and self.report.report.d) and self.report.report.d.aastren or nil
   		local alienArmsScore1,alienArmsScore2 = reportVoApi:getReportAlienArmsData(alienArmsData,self.isAttacker)
	    table.insert(scoreTb,{alienArmsScore1[5],alienArmsScore2[5]})
	    table.insert(titleTb,getlocal("alienArms_report_strong"))
	    maxScore = math.max(maxScore,math.max(alienArmsScore1[5],alienArmsScore2[5]))
   	end

   	-- 战争技能（战争指挥部）
   	if base.warDirectorSwitch == 1 and self.report.report and self.report.report.d and self.report.report.d.wdir then
   		local warDirectorData = (self.report.report and self.report.report.d) and self.report.report.d.wdir or nil
		local warDirectorScore1,warDirectorScore2 = reportVoApi:getWarDirectorSkillData(warDirectorData,self.isAttacker)
	    warDirectorScore1 = warDirectorVoApi:getReportWarSkillPower(warDirectorScore1[2])
	    warDirectorScore2 = warDirectorVoApi:getReportWarSkillPower(warDirectorScore2[2])
	    table.insert(scoreTb,{warDirectorScore1,warDirectorScore2})
	    table.insert(titleTb,getlocal("warDirect_skillPowerVs"))
	    maxScore = math.max(maxScore,math.max(warDirectorScore1,warDirectorScore2))
   	end

   	if base.AITroopsSwitch == 1 and self.report.aitroops then
   		local aiTb,qdTb = reportVoApi:getReportAIData(self.report.aitroops,self.isAttacker)
	    table.insert(scoreTb,qdTb)
	    table.insert(titleTb,getlocal("aiTroops_lb98"))
	    maxScore = math.max(maxScore,math.max(qdTb[1], qdTb[2]))
   	end

   	-- 精锐技能（精英战舰）
   	if base.eliteShipSwitch == 1 and self.report.report and self.report.report.d and self.report.report.d.eliteShip then
	    local mySkillData,enemySkillData = reportVoApi:getEliteShipSkillData(self.report,self.isAttacker)
	    local myFleetStar,enemyFleetStar = reportVoApi:getEliteShipFleetStarData(self.report,self.isAttacker)
	    local eliteShipScore1 = eliteShipVoApi:getEliteShipScore(myFleetStar,mySkillData)
	    local eliteShipScore2 = eliteShipVoApi:getEliteShipScore(enemyFleetStar,enemySkillData)
	    table.insert(scoreTb,{eliteShipScore1,eliteShipScore2})
	    table.insert(titleTb,getlocal("eliteShip_skillPowerVs"))
	    maxScore = math.max(maxScore,math.max(eliteShipScore1,eliteShipScore2))
   	end

   	-- 海域科技
   	if base.domainTechSwitch == 1 then
	    local score1,score2 = reportVoApi:getDomainTechData(self.report,self.isAttacker,1)
	    table.insert(scoreTb,{score1,score2})
	    table.insert(titleTb,getlocal("domainTech_powerVs"))
	    maxScore = math.max(maxScore,math.max(score1,score2))
   	end

   	-- 配件反应堆
   	if base.reactorSwitch == 1 then
	    local score1,score2 = reportVoApi:getReactorPowerData(self.report,self.isAttacker)
	    table.insert(scoreTb,{score1,score2})
	    table.insert(titleTb,getlocal("reactor_name"))
	    maxScore = math.max(maxScore,math.max(score1,score2))
   	end

	-- 飞艇
	if warAirShipVoApi:checkSysOpen() == true and self.report.report and self.report.report.d and self.report.report.d.asreport then
		local asData1, asData2 = reportVoApi:getAirShipBattleData(self.report,self.isAttacker)
		local asScore1 = asData1[6] or 0
		local asScore2 = asData2[6] or 0
		table.insert(scoreTb, {asScore1, asScore2})
		table.insert(titleTb, getlocal("warAirShip_report_powerVs"))
		maxScore = math.max(maxScore,math.max(asScore1,asScore2))
	end

	-- 机甲
	if mechaVoApi:checkOpen() == true and self.report.report and self.report.report.d and self.report.report.d.mechainfo then
		local asData1, asData2 = reportVoApi:getMechaInfoData(self.report,self.isAttacker)
		local asScore1 = asData1[2] or 0
		local asScore2 = asData2[2] or 0
		table.insert(scoreTb, {asScore1, asScore2})
		table.insert(titleTb, getlocal("mecha_power_word"))
		maxScore = math.max(maxScore,math.max(asScore1,asScore2))
	end

	-- 船坞改造厂
	if dockRefitVoApi:checkOpen() == true and self.report.report and self.report.report.d and self.report.report.d.dock then
		local asData1, asData2 = reportVoApi:getDockRefitInfoData(self.report,self.isAttacker)
		local asScore1 = asData1[2] or 0
		local asScore2 = asData2[2] or 0
		table.insert(scoreTb, {asScore1, asScore2})
		table.insert(titleTb, getlocal("dockRefit_report_power"))
		maxScore = math.max(maxScore,math.max(asScore1,asScore2))
	end

	-- 战舰档案
	if shipArcVoApi:checkSysOpen(false) == true and self.report.report and self.report.report.d and self.report.report.d.shiparc then
		local asData1, asData2 = shipArcVoApi:getReportInfoData(self.report,self.isAttacker)
		local asScore1 = asData1 or 0
		local asScore2 = asData2 or 0
		table.insert(scoreTb, {asScore1, asScore2})
		table.insert(titleTb, getlocal("shipArc_lb_reportTitle"))
		maxScore = math.max(maxScore,math.max(asScore1,asScore2))
	end

	-- 军机五处
	if spyVoApi:isOpen() == true and self.report.report and self.report.report.d and self.report.report.d.spyreport then
		local asData1, asData2 = reportVoApi:getSpyInfoData(self.report,self.isAttacker)
		local asScore1 = asData1[1] or 0
		local asScore2 = asData2[1] or 0
		table.insert(scoreTb, {asScore1, asScore2})
		table.insert(titleTb, getlocal("spy_title")..getlocal("plane_power"))
		maxScore = math.max(maxScore,math.max(asScore1,asScore2))
	end

	-- 战地孤岛
	if warLandVoApi:checkOpen() == true and self.report.warLandBoom then
		local asData1, asData2 = reportVoApi:getWarLandData(self.report,self.isAttacker)
		local asScore1 = asData1 or 0
		local asScore2 = asData2 or 0
		table.insert(scoreTb, {asScore1, asScore2})
		table.insert(titleTb, getlocal("warLand_emailPower"))
		maxScore = math.max(maxScore,math.max(asScore1,asScore2))
	end

	local function refreshTv(...)
		PlayEffect(audioCfg.mouseClick)
		if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
	    	if self.detailShowFlag == true then
	    		self.detailShowFlag = nil
	    	else
		    	self.detailShowFlag = true --点击显示养成详情
		    end
	    	if self.tv then
	    		local recordPoint=self.tv:getRecordPoint()
				self.tv:reloadData()
				if self.detailShowFlag == true and self.detailDialog and self.detailDialog.getDetailShowHeight then
					recordPoint.y = recordPoint.y - self.detailDialog:getDetailShowHeight()
				else
					recordPoint.y = 0
				end
				self.tv:recoverToRecordPoint(recordPoint)
	    	end
	    end
	end
    
	if cell and scoreTb and titleTb and maxScore and cellHight then
		local cellWidth = self:showReportInfoTitle(cell,getlocal("report_optimize_growTitle"),cellHight)

	    local function nilFunc( ... )
			-- body
		end
	    local posY = cellHight - 50 - 20 - 30
	    local leftWidth = 150
	    local maxWidth = cellWidth - leftWidth - 40
	    local leftBgWidth,rightBgWidth
	    for i=1,SizeOfTable(scoreTb) do
	    	local scoreTitleLb = GetTTFLabelWrap(titleTb[i],18,CCSizeMake(leftWidth-20,0),kCCTextAlignmentRight,kCCVerticalTextAlignmentCenter)
		    scoreTitleLb:setAnchorPoint(ccp(1,0.5))
		    scoreTitleLb:setPosition(ccp(leftWidth-10,posY))
		    cell:addChild(scoreTitleLb)
		    scoreTitleLb:setColor(G_ColorGreen)

		    local myScoreLb = GetTTFLabel(FormatNumber(scoreTb[i][1]),18)
		    myScoreLb:setAnchorPoint(ccp(0,0.5))
		    myScoreLb:setPosition(ccp(leftWidth,posY+15))
		    if scoreTb[i][1] > 0 then
		    	leftBgWidth = math.max(math.min((scoreTb[i][1]/maxScore) * maxWidth,maxWidth),3)
		    	local leftBg = LuaCCScale9Sprite:createWithSpriteFrameName("report_barBlue.png",CCRect(1,1,1,1),nilFunc)
			    leftBg:setContentSize(CCSizeMake(leftBgWidth,30))
			    -- local leftBg = CCSprite:createWithSpriteFrameName("report_barBlue.png")
			    leftBg:setAnchorPoint(ccp(0,0))
			    -- leftBg:setScaleX(leftBgWidth/leftBg:getContentSize().width)
			    -- leftBg:setScaleY(30/leftBg:getContentSize().height)
			    -- leftBg:setColor(G_ColorGreen)
			    leftBg:setPosition(ccp(leftWidth,posY))
			    cell:addChild(leftBg)

			    myScoreLb:setPosition(ccp(leftWidth + math.max(leftBgWidth/2 - myScoreLb:getContentSize().width/2,0),posY+15))
			end
			cell:addChild(myScoreLb)


			local enemyScoreLb = GetTTFLabel(FormatNumber(scoreTb[i][2]),18)
		    enemyScoreLb:setAnchorPoint(ccp(0,0.5))
		    enemyScoreLb:setPosition(ccp(leftWidth,posY-15))
	        
	        if scoreTb[i][2] > 0 then
	        	rightBgWidth = math.max(math.min((scoreTb[i][2]/maxScore) * maxWidth,maxWidth),3)
	        	local rightBg = LuaCCScale9Sprite:createWithSpriteFrameName("report_barOrange.png",CCRect(1,1,1,1),nilFunc)
			    rightBg:setContentSize(CCSizeMake(rightBgWidth,30))
			    -- local rightBg = CCSprite:createWithSpriteFrameName("report_barOrange.png")
			    rightBg:setAnchorPoint(ccp(0,1))
			    -- rightBg:setScaleX(rightBgWidth/rightBg:getContentSize().width)
			    -- rightBg:setScaleY(30/rightBg:getContentSize().height)
			    -- rightBg:setColor(G_ColorRed)
			    rightBg:setPosition(ccp(leftWidth,posY))
			    cell:addChild(rightBg)

			    enemyScoreLb:setPosition(ccp(leftWidth + math.max(rightBgWidth/2 - enemyScoreLb:getContentSize().width/2,0),posY-15))
			end
			cell:addChild(enemyScoreLb)

		    posY = posY - 80
		end


		local lineSp=LuaCCScale9Sprite:createWithSpriteFrameName("report_barBlue.png",CCRect(1,1,1,1),nilFunc)
	    lineSp:setContentSize(CCSizeMake(maxWidth+10,3))
		--CCSprite:createWithSpriteFrameName("report_barBlue.png")
		-- lineSp:setScaleY(3)
		-- lineSp:setScaleX((cellWidth - leftWidth)/lineSp:getContentSize().width)
		lineSp:setAnchorPoint(ccp(0,0))
		lineSp:setPosition(ccp(leftWidth,115))
		cell:addChild(lineSp)

        local height = 80 * SizeOfTable(scoreTb) + 10
		local lineSp2=LuaCCScale9Sprite:createWithSpriteFrameName("report_barBlue.png",CCRect(1,1,1,1),nilFunc)
	    lineSp2:setContentSize(CCSizeMake(height,3))
		lineSp2:setAnchorPoint(ccp(0,0))
		lineSp2:setPosition(ccp(leftWidth,115))
		cell:addChild(lineSp2)
		lineSp2:setRotation(-90)

	    local detailBg=LuaCCScale9Sprite:createWithSpriteFrameName("TaskHeaderBg.png",CCRect(20, 20, 10, 10),refreshTv)
	    detailBg:setContentSize(CCSizeMake(cellWidth, 50))
	    detailBg:ignoreAnchorPointForPosition(false)
	    detailBg:setAnchorPoint(ccp(0,0))
	    detailBg:setPosition(ccp(0,0))
	    detailBg:setIsSallow(false)
	    detailBg:setTouchPriority(-(self.layerNum-1)*20-5)
	    cell:addChild(detailBg,2)

	    local detailLb = GetTTFLabel(getlocal("report_optimize_growDetail"),30)
	    detailLb:setAnchorPoint(ccp(0.5,0.5))
	    detailLb:setPosition(getCenterPoint(detailBg))
	    detailBg:addChild(detailLb)

		local arrow=CCSprite:createWithSpriteFrameName("acAnni_arrow.png")
		arrow:setAnchorPoint(ccp(0.5,0.5))
		arrow:setScale(50/math.max(arrow:getContentSize().width,arrow:getContentSize().height))
		arrow:setPosition(ccp(detailBg:getContentSize().width/2 - detailLb:getContentSize().width/2 - 30,detailBg:getContentSize().height/2))
		detailBg:addChild(arrow)
		if self.detailShowFlag == true then
			arrow:setRotation(180)
		else
			arrow:setRotation(0)
		end

		local function beStrongCallback()
			if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
				if G_checkClickEnable()==false then
					do return end
				else
					base.setWaitTime=G_getCurDeviceMillTime()
				end
				PlayEffect(audioCfg.mouseClick)
				if playerVoApi then
					G_closeAllCommonDialog()
					playerVoApi:showPowerGuideDialog(3)
				end
			end
		end
		local fsize=25
		if G_isLongLanguage() then
			fsize=18
		end
		local strongItem = GetButtonItem("report_btn.png","report_btnDown.png","report_btnDown.png",beStrongCallback,nil,getlocal("report_optimize_beStrong"),fsize)
		local strongMenu=CCMenu:createWithItem(strongItem)
		strongMenu:setPosition(ccp(60,80))
		strongMenu:setTouchPriority(-(self.layerNum-1)*20-5)
		cell:addChild(strongMenu)
	end
end

function reportBaseShow:showReportInfoForStrong(leftBg,rightBg,scoreStr,myScore,enemyScore,callback,posY)
	local fontSize = 24
	local scoreLb1=GetTTFLabelWrap(scoreStr,fontSize,CCSizeMake(leftBg:getContentSize().width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
	scoreLb1:setAnchorPoint(ccp(0.5,1))
	scoreLb1:setPosition(ccp(leftBg:getContentSize().width/2,posY))
	leftBg:addChild(scoreLb1)
	scoreLb1:setColor(G_ColorGreen)

	local scoreLb2=GetTTFLabelWrap(scoreStr,fontSize,CCSizeMake(rightBg:getContentSize().width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
	scoreLb2:setAnchorPoint(ccp(0.5,1))
	scoreLb2:setPosition(ccp(rightBg:getContentSize().width/2,posY))
	rightBg:addChild(scoreLb2)
	scoreLb2:setColor(G_ColorGreen)	

	local myScoreLb=GetTTFLabel(myScore,fontSize)
	myScoreLb:setAnchorPoint(ccp(0.5,1))
	myScoreLb:setPosition(ccp(leftBg:getContentSize().width/2,posY - scoreLb1:getContentSize().height - 10))
	leftBg:addChild(myScoreLb)

	local enemyScoreLb=GetTTFLabel(enemyScore,fontSize)
	enemyScoreLb:setAnchorPoint(ccp(0.5,1))
	enemyScoreLb:setPosition(ccp(rightBg:getContentSize().width/2,posY - scoreLb2:getContentSize().height - 10))
	rightBg:addChild(enemyScoreLb)

	if myScore < enemyScore then
		local function beStrongCallback()
			if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
				if G_checkClickEnable()==false then
					do return end
				else
					base.setWaitTime=G_getCurDeviceMillTime()
				end
				PlayEffect(audioCfg.mouseClick)
				if callback then
					callback()
				end
			end
		end
		local fsize=25
		if G_isLongLanguage() then
			fsize=18
		end
		local strongItem = GetButtonItem("report_btn.png","report_btnDown.png","report_btnDown.png",beStrongCallback,nil,getlocal("report_optimize_beStrong"),fsize)
		local strongMenu=CCMenu:createWithItem(strongItem)
		strongMenu:setPosition(ccp(leftBg:getContentSize().width/2,self.btnSpace/2))
		strongMenu:setTouchPriority(-(self.layerNum-1)*20-5)
		leftBg:addChild(strongMenu)
	end
end

--将领对比
function reportBaseShow:showReportInfoHero(cell,cellHight)
	local heroTb,scoreTb = reportVoApi:getReportHeroData(self.report.hero,self.isAttacker)
	local myHero=heroTb[1]
	local enemyHero=heroTb[2]
	local myScore=scoreTb[1]
	local enemyScore=scoreTb[2]
	if cell and myHero and enemyHero and myScore and enemyScore and cellHight then
		local cellWidth,leftBg,rightBg = self:showReportInfoTitle(cell,getlocal("report_optimize_heroTitle"),cellHight,true,getlocal("report_hero_owner"),getlocal("report_hero_enemy"))
		local posX,posY
		local wSpace=self.iconSpace
		local hSpace=self.iconSpace
		for i=1,6 do
			posX=leftBg:getContentSize().width/2+self.iconSize/2+wSpace/2-math.floor((i-1)/3)*(self.iconSize+wSpace)
			posY=leftBg:getContentSize().height-self.iconSize/2-((i-1)%3)*(self.iconSize+hSpace) - 50
			
			local mHid=nil
			local mLevel=nil
			local mProductOrder=nil
			if myHero and myHero[i] and myHero[i] ~= "" then
				local myHeroArr=Split(myHero[i],"-")
				mHid=myHeroArr[1]
				mLevel=myHeroArr[2]
				mProductOrder=myHeroArr[3]
			end
			local adjutants = heroAdjutantVoApi:decodeAdjutant(myHero[i])
			local myIcon=heroVoApi:getHeroIcon(mHid,mProductOrder,false,nil,nil,nil,nil,{adjutants=adjutants})
			if myIcon then
				myIcon:setScale(self.iconSize/myIcon:getContentSize().width)
				myIcon:setPosition(ccp(posX,posY))
				leftBg:addChild(myIcon,2)
			end

			local ehid=nil
			local elevel=nil
			local eproductOrder=nil
			if enemyHero and enemyHero[i] and enemyHero[i] ~= "" then
				local enemyHeroArr=Split(enemyHero[i],"-")
				ehid=enemyHeroArr[1]
				elevel=enemyHeroArr[2]
				eproductOrder=enemyHeroArr[3]
			end
			posX=rightBg:getContentSize().width/2+self.iconSize/2+wSpace/2-math.floor((i-1)/3)*(self.iconSize+wSpace)
			local adjutantsEnemy = heroAdjutantVoApi:decodeAdjutant(enemyHero[i])
			local enemyIcon=heroVoApi:getHeroIcon(ehid,eproductOrder,false,nil,nil,nil,nil,{adjutants=adjutantsEnemy})
			if enemyIcon then
				enemyIcon:setScale(self.iconSize/enemyIcon:getContentSize().width)
				enemyIcon:setPosition(ccp(posX,posY))
				rightBg:addChild(enemyIcon,2)
			end
		end

		posY=leftBg:getContentSize().height - 50 - 2*(self.iconSize+hSpace) - self.iconSize - 10

	    local function beStrongCallback()
			G_goToDialog("jz",3,true)
		end
		self:showReportInfoForStrong(leftBg,rightBg,getlocal("report_hero_score"),myScore,enemyScore,beStrongCallback,posY)
    end
end

--配件对比
function reportBaseShow:showReportInfoAccessory(cell,cellHight)
	local accessoryTab,scoreTb = reportVoApi:getReportAccessoryData(self.report.accessory,self.isAttacker)
    local myScore=scoreTb[1]
	local enemyScore=scoreTb[2]
	local myTab=accessoryTab[1]
	local enemyTab=accessoryTab[2]

	if cell and myTab and enemyTab and myScore and enemyScore  and cellHight then
		local cellWidth,leftBg,rightBg = self:showReportInfoTitle(cell,getlocal("report_optimize_accessoryTitle"),cellHight,true,getlocal("report_optimize_accessory_owner"),getlocal("report_optimize_accessory_enemy"))

		local function tipTouch()
	        local sd=smallDialog:new()
	        local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,{" ",getlocal("report_accessory_desc")," "},25)
	        sceneGame:addChild(dialogLayer,self.layerNum+1)
	        dialogLayer:setPosition(ccp(0,0))
	    end
	    local tipItem = GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",tipTouch,11,nil,nil)
	    local spScale=0.7
	    tipItem:setScale(spScale)
	    local tipMenu = CCMenu:createWithItem(tipItem)
	    tipMenu:setPosition(ccp(cellWidth-tipItem:getContentSize().width/2*spScale+10,cellHight-50-tipItem:getContentSize().height/2*spScale))
	    tipMenu:setTouchPriority(-(self.layerNum-1)*20-3)
	    cell:addChild(tipMenu,5)
	    
	    local iSize=40
	    local posX,posY
		
		local maxNum = accessoryVoApi:getMaxQuality()
		for i=1,maxNum do
			posX = 30 + (1-(i%2)) * 150
			posY = leftBg:getContentSize().height - 50 - 25 - (math.ceil(i/2) - 1)*50
			if myTab[i] and tonumber(myTab[i]) and tonumber(myTab[i])>=0 then				    		
				local icon=CCSprite:createWithSpriteFrameName("report_point"..i..".png")
				local scale=iSize/icon:getContentSize().width
		        icon:setScale(scale)
		        icon:setPosition(ccp(posX+iSize/2,posY))
		        leftBg:addChild(icon)

				local numLb=GetTTFLabel(tostring(myTab[i] or 0),25)
		        numLb:setPosition(ccp(posX+iSize+15,posY))
		        leftBg:addChild(numLb,1)
		    end

		    if enemyTab[i] and tonumber(enemyTab[i]) and tonumber(enemyTab[i])>=0 then				    		
				local icon=CCSprite:createWithSpriteFrameName("report_point"..i..".png")
				local scale=iSize/icon:getContentSize().width
		        icon:setScale(scale)
		        icon:setPosition(ccp(posX+iSize/2,posY))
		        rightBg:addChild(icon,1)

				local numLb=GetTTFLabel(tostring(enemyTab[i] or 0),25)
		        numLb:setPosition(ccp(posX+iSize+15,posY))
		        rightBg:addChild(numLb,1)
		    end
		end
		posY = leftBg:getContentSize().height - 50 - math.ceil(maxNum/2)*50 - 10

		local function beStrongCallback()
			G_goToDialog("au",3,true)
		end
		self:showReportInfoForStrong(leftBg,rightBg,getlocal("report_optimize_accessory_score"),myScore,enemyScore,beStrongCallback,posY)
    end
end

--海兵方阵对比
function reportBaseShow:showReportInfoArmor(cell,cellHight)
	local armorTab,scoreTb = reportVoApi:getReportArmorData(self.report.armor,self.isAttacker)
	local myScore=scoreTb[1]
	local enemyScore=scoreTb[2]
	local myTab=armorTab[1]
	local enemyTab=armorTab[2]

	if cell and myTab and enemyTab and myScore and enemyScore and cellHight then
		local cellWidth,leftBg,rightBg = self:showReportInfoTitle(cell,getlocal("report_optimize_armorTitle"),cellHight,true,getlocal("report_optimize_armor_owner"),getlocal("report_optimize_armor_enemy"))
	    local iSize=30
	    local posX,posY
			
	    local maxRow = 2
	    local maxColorNum = 4
	    if armorMatrixVoApi:checkArmorShopOpen()==true then
	    	maxRow = 3
	    	maxColorNum = 6
	    end

		for i=1,maxColorNum do
			posX = 30 + (1-(i%2)) * 150
			posY = leftBg:getContentSize().height - 50 - 25 - (math.ceil(i/2) - 1)*50
				
			local iconL=CCSprite:createWithSpriteFrameName("report_point"..(i-1)..".png")
	        iconL:setScale(iSize/iconL:getContentSize().width)
	        iconL:setPosition(ccp(posX+iSize/2,posY))
	        leftBg:addChild(iconL)

			local numLbL=GetTTFLabel(tostring(myTab[i] or 0),25)
	        numLbL:setPosition(ccp(posX+iSize+15,posY))
	        leftBg:addChild(numLbL,1)

			local iconR=CCSprite:createWithSpriteFrameName("report_point"..(i-1)..".png")
	        iconR:setScale(iSize/iconR:getContentSize().width)
	        iconR:setPosition(ccp(posX+iSize/2,posY))
	        rightBg:addChild(iconR,1)

			local numLbR=GetTTFLabel(tostring(enemyTab[i] or 0),25)
	        numLbR:setPosition(ccp(posX+iSize+15,posY))
	        rightBg:addChild(numLbR,1)
		end

		posY = leftBg:getContentSize().height - 50 - maxRow*50 - 10

		local function beStrongCallback()
			G_goToDialog2New("armorMatrix",3,true)
		end
		self:showReportInfoForStrong(leftBg,rightBg,getlocal("report_optimize_armorStrong"),myScore,enemyScore,beStrongCallback,posY)
	end
end

--超级武器对比
function reportBaseShow:showReportInfoSuperWeapon(cell,cellHight)
	local myEquip,enemyEquip = reportVoApi:getReportSuperEquipData(self.report.superEquip,self.isAttacker)
	local myTreeSkill,enemyTreeSkill = nil,nil
	if self.report.report and self.report.report.d and self.report.report.d.sequipSkill then
		myTreeSkill,enemyTreeSkill=reportVoApi:getReportSuperEquipTechTreeSkill(self.report.report.d.sequipSkill,self.isAttacker)
	end
	if cell and cellHight then
		local cellWidth,leftBg,rightBg = self:showReportInfoTitle(cell,getlocal("report_optimize_superWeaponTitle"),cellHight,true,getlocal("superEquip_emailOwn"),getlocal("superEquip_emailEnemy"))

		local myEquipCfg,myEquipSkill,myEquipStrong,myEquipVo
		local enemyEquipCfg,enemyEquipSkill,enemyEquipStrong,enemyEquipVo
		local myEquipArr,enemyEquipArr
		if myEquip and myEquip ~= 0 and myEquip ~= "" then
			myEquipArr = Split(myEquip,"-")
			if myEquipArr and SizeOfTable(myEquipArr) > 1 then
                myEquipCfg = superEquipVoApi:getEquipCfgById(myEquipArr[1])
                local attUp,strong,posTb = superEquipVoApi:getAttAndStrongAndSkillForReport(myEquipArr)
                myEquipSkill = superEquipVoApi:getSEMasterSkillsByPosTb(posTb,myEquipArr)
			    myEquipStrong = strong
			else
		        myEquipCfg,myEquipVo = superEquipVoApi:getEquipCfgById(myEquip)
		        if myEquipCfg then
		        	if myEquipCfg.skill then
				        myEquipSkill = myEquipCfg.skill
				    end
				    if myEquipCfg.redKey then
						myEquip = myEquipCfg.redKey
					end
			        myEquipStrong=myEquipCfg.qiangdu
			    end
			end
		end

		if enemyEquip and enemyEquip ~= 0 and enemyEquip ~= "" then
			enemyEquipArr = Split(enemyEquip,"-")
			if enemyEquipArr and SizeOfTable(enemyEquipArr) > 1 then
                enemyEquipCfg = superEquipVoApi:getEquipCfgById(enemyEquipArr[1])
                local attUp,strong,posTb = superEquipVoApi:getAttAndStrongAndSkillForReport(enemyEquipArr)
                enemyEquipSkill = superEquipVoApi:getSEMasterSkillsByPosTb(posTb,enemyEquipArr)
                
			    enemyEquipStrong = strong
			else
		        enemyEquipCfg,enemyEquipVo = superEquipVoApi:getEquipCfgById(enemyEquip)
		        if enemyEquipCfg then
		        	if enemyEquipCfg.skill then
				        enemyEquipSkill = enemyEquipCfg.skill
				    end
				    if enemyEquipCfg.redKey then
						enemyEquip = enemyEquipCfg.redKey
					end
			        enemyEquipStrong=enemyEquipCfg.qiangdu
			    end
			end
		end

		local myEquipIcon
	    if myEquip and myEquip ~= 0 and myEquip ~= "" then
	    	if myEquipArr and SizeOfTable(myEquipArr) > 1 then
				local _,__,posTb = superEquipVoApi:getAttAndStrongAndSkillForReport(myEquipArr)
	    		local colorTb = superEquipVoApi:getMasterPosEquipColorTbByPosTb(posTb)
                myEquipIcon = superEquipVoApi:getMasterIconWithBg(myEquipArr[1],myEquipStrong,myEquipArr[5],colorTb)
	    	else
		        myEquipIcon = superEquipVoApi:getEquipIcon(myEquip,nil,nil,nil,myEquipStrong,nil,nil,nil,myEquipVo)
		    end
	    else
	    	myEquipIcon = superEquipVoApi:getEquipIconNull()
	    end
	    myEquipIcon:setAnchorPoint(ccp(0.5,1))
	    myEquipIcon:setPosition(ccp(leftBg:getContentSize().width/2,leftBg:getContentSize().height - 50))
	    leftBg:addChild(myEquipIcon)
	    
	    local enemyEquipIcon
	    if enemyEquip and enemyEquip ~= 0 and enemyEquip ~= "" then
	    	if enemyEquipArr and SizeOfTable(enemyEquipArr) > 1 then
				local _,__,posTb = superEquipVoApi:getAttAndStrongAndSkillForReport(enemyEquipArr)
                local colorTb = superEquipVoApi:getMasterPosEquipColorTbByPosTb(posTb)
                enemyEquipIcon = superEquipVoApi:getMasterIconWithBg(enemyEquipArr[1],enemyEquipStrong,enemyEquipArr[5],colorTb)
	    	else
		        enemyEquipIcon = superEquipVoApi:getEquipIcon(enemyEquip,nil,nil,nil,enemyEquipStrong,nil,nil,nil,enemyEquipVo)
	        end
	    else
	    	enemyEquipIcon = superEquipVoApi:getEquipIconNull()
	    end
	    enemyEquipIcon:setAnchorPoint(ccp(0.5,1))
	    enemyEquipIcon:setPosition(ccp(rightBg:getContentSize().width/2,rightBg:getContentSize().height - 50))
	    rightBg:addChild(enemyEquipIcon)

	    local gsize = 28
	    -- if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
	    --     gsize = 22
	    -- end
	    --我方装备信息（技能+强度）
	    if myEquipSkill ~= nil then
	    	if myEquipArr and SizeOfTable(myEquipArr) > 1 then
	    		local startY = leftBg:getContentSize().height - 50 - myEquipIcon:getContentSize().height - 25
		    	for i=1,SizeOfTable(myEquipSkill) do
		    		local mySkillLb=GetTTFLabelWrap(superEquipVoApi:getEquipSkillNameById(myEquipSkill[i][1],myEquipSkill[i][2]),gsize,CCSizeMake(leftBg:getContentSize().width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
					mySkillLb:setAnchorPoint(ccp(0.5,0.5))
					mySkillLb:setPosition(ccp(leftBg:getContentSize().width/2,startY))
					leftBg:addChild(mySkillLb)
					startY = startY - 50
		    	end
		    else
				local mySkillLb=GetTTFLabelWrap(superEquipVoApi:getEquipSkillNameById(myEquipSkill[1],myEquipSkill[2]),gsize,CCSizeMake(leftBg:getContentSize().width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
				mySkillLb:setAnchorPoint(ccp(0.5,0.5))
				mySkillLb:setPosition(ccp(leftBg:getContentSize().width/2,leftBg:getContentSize().height - 50 - myEquipIcon:getContentSize().height - 25))
				leftBg:addChild(mySkillLb)
			end
		end

	    --敌方装备信息（技能+强度）
	    if enemyEquipSkill ~= nil then
	    	if enemyEquipArr and SizeOfTable(enemyEquipArr) > 1 then
	    		local startY = rightBg:getContentSize().height - 50 - enemyEquipIcon:getContentSize().height - 25
		    	for i=1,SizeOfTable(enemyEquipSkill) do
	                local enemySkillLb=GetTTFLabelWrap(superEquipVoApi:getEquipSkillNameById(enemyEquipSkill[i][1],enemyEquipSkill[i][2]),gsize,CCSizeMake(rightBg:getContentSize().width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
					enemySkillLb:setAnchorPoint(ccp(0.5,0.5))
					enemySkillLb:setPosition(ccp(rightBg:getContentSize().width/2,startY))--85
					rightBg:addChild(enemySkillLb)
					startY = startY - 50
				end
	    	else
				local enemySkillLb=GetTTFLabelWrap(superEquipVoApi:getEquipSkillNameById(enemyEquipSkill[1],enemyEquipSkill[2]),gsize,CCSizeMake(rightBg:getContentSize().width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
				enemySkillLb:setAnchorPoint(ccp(0.5,0.5))
				enemySkillLb:setPosition(ccp(rightBg:getContentSize().width/2,rightBg:getContentSize().height - 50 - enemyEquipIcon:getContentSize().height - 25))--85
				rightBg:addChild(enemySkillLb)
			end
		end

		if enemyEquipStrong and ((myEquipStrong and myEquipStrong < enemyEquipStrong) or (myEquipStrong == nil)) then
			local function beStrongCallback()
				if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
					if G_checkClickEnable()==false then
						do return end
					else
						base.setWaitTime=G_getCurDeviceMillTime()
					end
					PlayEffect(audioCfg.mouseClick)
					G_goToDialog2New("superEquip",3,true)
				end
			end

			local fsize=25
			if G_isLongLanguage() then
				fsize=18
			end
			local strongItem = GetButtonItem("report_btn.png","report_btnDown.png","report_btnDown.png",beStrongCallback,nil,getlocal("report_optimize_beStrong"),fsize)
			local strongMenu=CCMenu:createWithItem(strongItem)
			strongMenu:setPosition(ccp(leftBg:getContentSize().width/2,self.btnSpace/2))
			strongMenu:setTouchPriority(-(self.layerNum-1)*20-5)
			leftBg:addChild(strongMenu)
		end

		-- 添加装备技能图标
	    if redEquipVoApi:techTreeOpen()==true then
	    	local function showEquipSkillIcon(skillStr,parent)
	    		local classId,skillId = redEquipVoApi:getClassAndSkillId(skillStr)
		        local cfg = redEquipVoApi:getTreeSkillCfg(classId,skillId)
		        if cfg then
		            local skillIconSp1 = CCSprite:createWithSpriteFrameName(cfg.icon)
		            skillIconSp1:setAnchorPoint(ccp(0.5,0.5))
		            skillIconSp1:setPosition(163,165)
		            skillIconSp1:setScale(35/skillIconSp1:getContentSize().height)
		            parent:addChild(skillIconSp1,10)

		            local skillIconBg = CCSprite:createWithSpriteFrameName("equipTree_skillBg1.png")
		            skillIconBg:setAnchorPoint(ccp(0.5,0.5))
		            skillIconBg:setPosition(163,165)
		            skillIconBg:setScale(50/skillIconSp1:getContentSize().height)
		            parent:addChild(skillIconBg,9)
		        end
	    	end
	    	if myTreeSkill then
	    		showEquipSkillIcon(myTreeSkill,myEquipIcon)
		    end
		    if enemyTreeSkill then
	    		showEquipSkillIcon(enemyTreeSkill,enemyEquipIcon)
		    end
	    end
	end
end

--异星武器对比
function reportBaseShow:showReportInfoAlienWeapon(cell,cellHight)
	local alienWeaponTb,scoreTb,alienStoneTb = reportVoApi:getReportAlienWeaponData(self.report.alienWeapon,self.isAttacker)
	local myAlienWeapon=alienWeaponTb[1]
	local enemyAlienWeapon=alienWeaponTb[2]
	local myScore=scoreTb[1]
	local enemyScore=scoreTb[2]
	local myAlienStone=alienStoneTb[1]
	local enemyAlienStone=alienStoneTb[2]
	if cell and myAlienWeapon and enemyAlienWeapon and myScore and enemyScore and cellHight then
		local cellWidth,leftBg,rightBg = self:showReportInfoTitle(cell,getlocal("report_optimize_alienWeaponTitle"),cellHight,true)
		local posX,posY
		local heightDiff = 0
		if alienWeaponStoneVoApi:checkFuncOpen()==true then
			heightDiff = 20
		end
		local wSpace=self.iconSpace
		local hSpace=self.iconSpace+heightDiff
		for i=1,6 do
			posX=leftBg:getContentSize().width/2+self.iconSize/2+wSpace/2-math.floor((i-1)/3)*(self.iconSize+wSpace)
			posY=leftBg:getContentSize().height-self.iconSize/2-((i-1)%3)*(self.iconSize+hSpace) - 10
						
			--我方的
			local mAid=myAlienWeapon[i]
			local bgPic = "report_alienIcon.png"
			local awPic
			if mAid and mAid ~= 0 then
				local myWeaponCfg = alienWeaponVoApi:getWeaponCfgById(mAid)
				bgPic = alienWeaponVoApi:getWeaponIconBg(myWeaponCfg.color)
				awPic = alienWeaponVoApi:getWeaponPicById(mAid)
			end
			local myIcon = CCSprite:createWithSpriteFrameName(bgPic)
			if awPic then
		        local awSp= CCSprite:createWithSpriteFrameName(awPic)
		        awSp:setAnchorPoint(ccp(0.5,0.5))
		        awSp:setPosition(getCenterPoint(myIcon))
		        awSp:setScale((myIcon:getContentSize().width - 10)/awSp:getContentSize().width)
		        myIcon:addChild(awSp)

		        if alienWeaponStoneVoApi:checkFuncOpen()==true and myAlienStone then
			        local centerPosTb = G_getIconSequencePosx(2,18,myIcon:getContentSize().width/2,3)
			        local fitCfg = alienStoneCfg.fit[mAid]
			        local mStone = myAlienStone[i]
			        if fitCfg and mStone then
				        for k,v in pairs(fitCfg.color) do
				        	local picName = "alien_stone_small_slot_"..v..".png"
				        	for kk,vv in pairs(mStone) do
				        		if v==vv then
				        			picName = "alien_stone_small_icon_"..v..".png"
				        			do break end
				        		end
				        	end
				        	local stoneIcon = CCSprite:createWithSpriteFrameName(picName)
				        	stoneIcon:setAnchorPoint(ccp(0.5,1))
				        	stoneIcon:setPosition(centerPosTb[k],-10)
					        stoneIcon:setScale(20/stoneIcon:getContentSize().height)
					        myIcon:addChild(stoneIcon)
				        end
					end
				end
		    end

			if myIcon then
				myIcon:setScale(self.iconSize/myIcon:getContentSize().width)
				myIcon:setPosition(ccp(posX,posY))
				leftBg:addChild(myIcon,2)
			end

			--对方的
			local eAid=enemyAlienWeapon[i]
			local bgPic = "report_alienIcon.png"
			local awPic
			if eAid and eAid ~= 0 then
				local enemyWeaponCfg = alienWeaponVoApi:getWeaponCfgById(eAid)
				bgPic = alienWeaponVoApi:getWeaponIconBg(enemyWeaponCfg.color)
				awPic = alienWeaponVoApi:getWeaponPicById(eAid)
			end
			posX=rightBg:getContentSize().width/2+self.iconSize/2+wSpace/2-math.floor((i-1)/3)*(self.iconSize+wSpace)
			
	        local enemyIcon = CCSprite:createWithSpriteFrameName(bgPic)
	        if awPic then
		        local awSp= CCSprite:createWithSpriteFrameName(awPic)
		        awSp:setAnchorPoint(ccp(0.5,0.5))
		        awSp:setPosition(getCenterPoint(enemyIcon))
		        awSp:setScale((enemyIcon:getContentSize().width - 10)/awSp:getContentSize().width)
		        enemyIcon:addChild(awSp)

		        if alienWeaponStoneVoApi:checkFuncOpen()==true and enemyAlienStone then
			        local centerPosTb = G_getIconSequencePosx(2,18,enemyIcon:getContentSize().width/2,3)
			        local fitCfg = alienStoneCfg.fit[eAid]
			        local eStone = enemyAlienStone[i]
			        if fitCfg and eStone then
				        for k,v in pairs(fitCfg.color) do
				        	local picName = "alien_stone_small_slot_"..v..".png"
				        	for kk,vv in pairs(eStone) do
				        		if v==vv then
				        			picName = "alien_stone_small_icon_"..v..".png"
				        			do break end
				        		end
				        	end
				        	local stoneIcon = CCSprite:createWithSpriteFrameName(picName)
				        	stoneIcon:setAnchorPoint(ccp(0.5,1))
				        	stoneIcon:setPosition(centerPosTb[k],-10)
					        stoneIcon:setScale(20/stoneIcon:getContentSize().height)
					        enemyIcon:addChild(stoneIcon)
				        end
					end
				end
			end
			if enemyIcon then
				enemyIcon:setScale(self.iconSize/myIcon:getContentSize().width)
				enemyIcon:setPosition(ccp(posX,posY))
				rightBg:addChild(enemyIcon,2)
			end
		end
		-- posY=leftBg:getContentSize().height - 10 - 2*(self.iconSize+hSpace) - self.iconSize - 10
		posY=leftBg:getContentSize().height - 10 - 3*(self.iconSize+hSpace) - 10

		local function beStrongCallback()
			G_goToDialog2New("alienWeapon",3,true)
		end
		self:showReportInfoForStrong(leftBg,rightBg,getlocal("report_optimize_alienWStrong"),myScore,enemyScore,beStrongCallback,posY)
	end
end

--指挥官徽章对比
function reportBaseShow:showReportInfoMedal(cell,cellHight)
	local myMedal,enemyMedal = reportVoApi:getReportMedalData(self.report.badge,self.isAttacker)
	if cell and cellHight then
		local cellWidth,leftBg,rightBg = self:showReportInfoTitle(cell,getlocal("medal_report_optimize_title"),cellHight,true,getlocal("medal_report_owner"),getlocal("medal_report_enemy"))
		local posX,posY
		local wSpace=self.iconSpace
		local hSpace=self.iconSpace
		for i=1,6 do
			posX=leftBg:getContentSize().width/2+self.iconSize/2+wSpace/2-math.floor((i-1)/3)*(self.iconSize+wSpace)
			posY=leftBg:getContentSize().height-self.iconSize/2-((i-1)%3)*(self.iconSize+hSpace) - 50
			
			local mCfgId=nil--配置id
			local mLevel=nil--等级
			local mRank=nil--突破
			if myMedal and myMedal[i] and myMedal[i] ~= "" then
				local myArr=Split(myMedal[i],"-")
				mCfgId = myArr[1]
				mLevel = tonumber(myArr[2])
				mRank=tonumber(myArr[3])
			end
			local myIcon=medalVoApi:getMedalIconWithData(mCfgId,mLevel,mRank,nil,true)
			if myIcon then
				myIcon:setScale(self.iconSize/myIcon:getContentSize().width)
				myIcon:setPosition(ccp(posX,posY))
				leftBg:addChild(myIcon,2)
			end

			local eCfgId=nil--配置id
			local eLevel=nil--等级
			local eRank=nil--突破
			if enemyMedal and enemyMedal[i] and enemyMedal[i] ~= "" then
				local enemyArr=Split(enemyMedal[i],"-")
				eCfgId=enemyArr[1]
				eLevel=tonumber(enemyArr[2])
				eRank=tonumber(enemyArr[3])
			end
			posX=rightBg:getContentSize().width/2+self.iconSize/2+wSpace/2-math.floor((i-1)/3)*(self.iconSize+wSpace)
			local enemyIcon=medalVoApi:getMedalIconWithData(eCfgId,eLevel,eRank,nil,true)
			if enemyIcon then
				enemyIcon:setScale(self.iconSize/enemyIcon:getContentSize().width)
				enemyIcon:setPosition(ccp(posX,posY))
				rightBg:addChild(enemyIcon,2)
			end
		end

		posY=leftBg:getContentSize().height - 50 - 2*(self.iconSize+hSpace) - self.iconSize - 10

	    local function beStrongCallback()
			G_goToDialog2("medal",3,true)
		end
		local myScore=medalVoApi:getMedalStrongByMedalTb(myMedal)
		local enemyScore=medalVoApi:getMedalStrongByMedalTb(enemyMedal)
		self:showReportInfoForStrong(leftBg,rightBg,getlocal("medal_strong"),myScore,enemyScore,beStrongCallback,posY)
    end
end

-- 异星战略对比
function reportBaseShow:showReportInfoAlienArms(cell,cellHight)
	local alienArmsData = (self.report.report and self.report.report.d) and self.report.report.d.aastren or nil
	local myAlienArms,enemyAlienArms = reportVoApi:getReportAlienArmsData(alienArmsData,self.isAttacker)
	if cell and cellHight then
		local cellWidth,leftBg,rightBg = self:showReportInfoTitle(cell,getlocal("alienArms_report_optimize_title"),cellHight,true,getlocal("alienArms_report_owner"),getlocal("alienArms_report_enemy"))
		local posX,posY = 30,leftBg:getContentSize().height-50

		for k=1,5 do

			local fontLb1=GetTTFLabelWrap(getlocal("alienArms_report_font"..k),G_getLS(22,18),CCSizeMake(leftBg:getContentSize().width/2-20,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
			fontLb1:setAnchorPoint(ccp(0,1))
			fontLb1:setPosition(posX,posY)
			fontLb1:setColor(G_subTitleColor)
			leftBg:addChild(fontLb1,2)

			local scoreLb1=GetTTFLabelWrap(FormatNumber(myAlienArms[k]),G_getLS(22,18),CCSizeMake(leftBg:getContentSize().width/2-20,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
			scoreLb1:setAnchorPoint(ccp(0,0.5))
			scoreLb1:setPosition(fontLb1:getPositionX()+fontLb1:getContentSize().width,fontLb1:getPositionY()-fontLb1:getContentSize().height/2)
			leftBg:addChild(scoreLb1,2)

			local fontLb2=GetTTFLabelWrap(getlocal("alienArms_report_font"..k),G_getLS(22,18),CCSizeMake(rightBg:getContentSize().width/2-20,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
			fontLb2:setAnchorPoint(ccp(0,1))
			fontLb2:setPosition(posX+15,posY)
			fontLb2:setColor(G_subTitleColor)
			rightBg:addChild(fontLb2,2)

			local scoreLb2=GetTTFLabelWrap(FormatNumber(enemyAlienArms[k]),G_getLS(22,18),CCSizeMake(rightBg:getContentSize().width/2-20,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
			scoreLb2:setAnchorPoint(ccp(0,0.5))
			scoreLb2:setPosition(fontLb2:getPositionX()+fontLb2:getContentSize().width,fontLb2:getPositionY()-fontLb2:getContentSize().height/2)
			rightBg:addChild(scoreLb2,2)

			posY = posY - 37

		end
    end
end


--战术组件对比
function reportBaseShow:addReportTactical(cell,cellHight)
	local tacticalTmp
	if self.report.report and self.report.report.d and self.report.report.d.com then
		tacticalTmp = tacticalVoApi:formatBattleTactical(self.report.report.d.com)
	end
	local myTactical,enemyTactical = reportVoApi:getReportTacticalData(tacticalTmp,self.isAttacker)
	if cell and cellHight then
		local cellWidth,leftBg,rightBg = self:showReportInfoTitle(cell,getlocal("tactical_report_infoTitle"),cellHight,true,getlocal("tactical_report_my"),getlocal("tactical_report_enemy"))
		local posX,posY
		local wSpace=self.iconSpace
		local hSpace=self.iconSpace
		local iconSizeNew = 120
		for i=1,6 do
			posX=leftBg:getContentSize().width/2+iconSizeNew/2+wSpace/2-math.floor((i-1)/3)*(iconSizeNew+wSpace)
			posY=leftBg:getContentSize().height-iconSizeNew/2-((i-1)%3)*(iconSizeNew+hSpace) - 50
			
			local mVo=nil
			if myTactical and myTactical[i] then
				mVo = myTactical[i]
			end
			local myIcon=tacticalVoApi:getTacticalIconForReport(i,mVo)
			if myIcon then
				myIcon:setScale(iconSizeNew/myIcon:getContentSize().width)
				myIcon:setPosition(ccp(posX,posY))
				leftBg:addChild(myIcon,2)
			end

			local eVo=nil
			if enemyTactical and enemyTactical[i] then
				eVo = enemyTactical[i]
			end
			posX=rightBg:getContentSize().width/2+iconSizeNew/2+wSpace/2-math.floor((i-1)/3)*(iconSizeNew+wSpace)
			local enemyIcon=tacticalVoApi:getTacticalIconForReport(i,eVo)
			if enemyIcon then
				enemyIcon:setScale(iconSizeNew/enemyIcon:getContentSize().width)
				enemyIcon:setPosition(ccp(posX,posY))
				rightBg:addChild(enemyIcon,2)
			end
		end

		posY=leftBg:getContentSize().height - 50 - 2*(iconSizeNew+hSpace) - iconSizeNew - 10

	    local function beStrongCallback()
	    	G_closeAllCommonDialog()
			tacticalVoApi:showMainDialog(3)
		end
		local myScore=0
		if myTactical then
			myScore=tacticalVoApi:getStrongTotal(myTactical)
		end
		local enemyScore=0
		if enemyTactical then
			enemyScore=tacticalVoApi:getStrongTotal(enemyTactical)
		end
		self:showReportInfoForStrong(leftBg,rightBg,getlocal("tactical_strong"),myScore,enemyScore,beStrongCallback,posY)
    end
end

--战术组件对比
function reportBaseShow:addReportZJTZ(cell,cellHight)
	local myTactical,enemyTactical = reportVoApi:getReportZJTZData(self.report.report.d.fdq,self.isAttacker)
	if cell and cellHight then
		local cellWidth,leftBg,rightBg = self:showReportInfoTitle(cell,getlocal("zjtz_report_infoTitle"),cellHight,true,getlocal("zjtz_report_my"),getlocal("zjtz_report_enemy"))
		local posX,posY
		local wSpace=self.iconSpace
		local hSpace=self.iconSpace
		local iconSizeNew = 120
		for i=1,6 do
			posX=leftBg:getContentSize().width/2+iconSizeNew/2+wSpace/2-math.floor((i-1)/3)*(iconSizeNew+wSpace)
			posY=leftBg:getContentSize().height-iconSizeNew/2-((i-1)%3)*(iconSizeNew+hSpace) - 50
			
			local myIcon=zjtzVoApi:getTacticalIconForReport(i,myTactical[1][i])
			if myIcon then
				myIcon:setScale(iconSizeNew/myIcon:getContentSize().width)
				myIcon:setPosition(ccp(posX,posY))
				leftBg:addChild(myIcon,2)
			end

			posX=rightBg:getContentSize().width/2+iconSizeNew/2+wSpace/2-math.floor((i-1)/3)*(iconSizeNew+wSpace)
			local enemyIcon=zjtzVoApi:getTacticalIconForReport(i,enemyTactical[1][i])
			if enemyIcon then
				enemyIcon:setScale(iconSizeNew/enemyIcon:getContentSize().width)
				enemyIcon:setPosition(ccp(posX,posY))
				rightBg:addChild(enemyIcon,2)
			end
		end

		posY=leftBg:getContentSize().height - 50 - 2*(iconSizeNew+hSpace) - iconSizeNew - 10

	    local function beStrongCallback()
	    	G_closeAllCommonDialog()
			zjtzVoApi:showMainDialog(3)
		end
		local myScore=myTactical[2]
		local enemyScore=enemyTactical[2]
		self:showReportInfoForStrong(leftBg,rightBg,getlocal("tactical_strong"),myScore,enemyScore,beStrongCallback,posY)
    end
end

function reportBaseShow:showCellInfoByIdx(idIndex,cell,cellHeight,showReward,rewardIsLost)
	if idIndex and idIndex > 0 and cell and cellHeight and cellHeight > 0 then
		if idIndex == 1 then
            self:showReportInfo1(cell,cellHeight)
		elseif idIndex == 2 then
            self:showReportInfo2(cell,cellHeight,showReward,rewardIsLost)
		elseif idIndex == 3 then
            self:showReportInfo3(cell,cellHeight)
		elseif idIndex == 4 then
            self:showReportInfo4(cell,cellHeight)
		elseif idIndex > 4 then
			local classIndex = idIndex - 4
		    if classIndex <= SizeOfTable(self.showList) then
				local showClass = self.showList[classIndex]
				if showClass == "plane" then
                    self:addReportPlane(cell,cellHeight)
                elseif showClass == "planeOl" then
                    self:addReportPlaneOl(cell,cellHeight)
				elseif showClass == "hero" then
                    self:showReportInfoHero(cell,cellHeight)
				elseif showClass == "accessory" then
                    self:showReportInfoAccessory(cell,cellHeight)
				elseif showClass == "armorMatrix" then
                    self:showReportInfoArmor(cell,cellHeight)
				elseif showClass == "tender" then
                    self:addReportTender(cell,cellHeight)
				elseif showClass == "superEquip" then
                    self:showReportInfoSuperWeapon(cell,cellHeight)
				elseif showClass == "alienWeapon" then
                    self:showReportInfoAlienWeapon(cell,cellHeight)
                elseif showClass == "medal" then
                	self:showReportInfoMedal(cell,cellHeight)
                elseif showClass == "alienArms" then
                	self:showReportInfoAlienArms(cell,cellHeight)
                elseif showClass == "tactical" then
                    self:addReportTactical(cell,cellHeight)
                elseif showClass == "zjtz" then
                    self:addReportZJTZ(cell,cellHeight)
                elseif showClass == "warDirector" then
                    self:addReportWarDirector(cell,cellHeight)
                elseif showClass == "aitroops" then
                    self:addReportAI(cell,cellHeight)
                elseif showClass == "eliteShip" then
                    self:addReportEliteShip(cell,cellHeight)
				elseif showClass == "domainTech" then
                    self:addReportDomainTech(cell,cellHeight)
               	elseif showClass == "reactor" then
                    self:addReportReactor(cell,cellHeight)
                elseif showClass == "airship" then
                    self:addReportAirShip(cell,cellHeight)
               	elseif showClass == "mecha" then
                    self:addReportMecha(cell,cellHeight)
				elseif showClass == "dockRefit" then
                    self:addReportDockRefit(cell,cellHeight)
				elseif showClass == "shipFormation" then
                    self:addReportShipFormation(cell,cellHeight)
				elseif showClass == "spy" then
                    self:addReportSpy(cell,cellHeight)
				elseif showClass == "warLand" then
					self:addReportWarLand(cell,cellHeight)
				end
			end
		end
	end
end

--是否在邮件面板显示飞机信息
--rType:战报类型(暂时没用上，处理特殊需求) 1.邮件，2.军事演习，3远征，4.异星矿场，5.超级武器抢夺，6.军团跨服战
function reportBaseShow:isShowPlaneInReport(rType)
	if base.plane==1 and self.report and self.report.plane and ((self.report.plane[1] and self.report.plane[1][1] and self.report.plane[1][1]~=0) or (self.report.plane[2] and self.report.plane[2][1] and self.report.plane[2][1]~=0)) then
		return true
	end
	return false
end

--异星武器对比
function reportBaseShow:addReportPlaneOl(cell,cellHight)
	local planeOlTb,scoreTb = reportVoApi:getReportPlaneOlData(self.report.report.d.guozai,self.isAttacker)
	local myData=planeOlTb[1]
	local enemyData=planeOlTb[2]
	local myScore=scoreTb[1]
	local enemyScore=scoreTb[2]
	if cell and myData and enemyData and myScore and enemyScore and cellHight then
		local cellWidth,leftBg,rightBg = self:showReportInfoTitle(cell,getlocal("report_optimize_planeOl"),cellHight,true,getlocal("plane2_report_my"),getlocal("plane2_report_enemy"))
		local posX,posY
		local heightDiff = 0
		if alienWeaponStoneVoApi:checkFuncOpen()==true then
			heightDiff = 20
		end
		local wSpace=self.iconSpace
		local hSpace=self.iconSpace+heightDiff
		for i=1,8 do
			-- posX=leftBg:getContentSize().width/2+self.iconSize/2+wSpace/2-math.floor((i-1)/3)*(self.iconSize+wSpace)
			-- posY=leftBg:getContentSize().height-self.iconSize/2-((i-1)%3)*(self.iconSize+hSpace) - 10
			posX=leftBg:getContentSize().width/2-self.iconSize/2-wSpace/2+math.floor((i-1)%2)*(self.iconSize+wSpace)
			posY=leftBg:getContentSize().height-self.iconSize/2-math.floor((i-1)/2)*(self.iconSize+hSpace) - 50			
			--我方的
			local mStr=myData[i+1]
			local myIcon
			if mStr and mStr ~= 0 then
				local mTb = Split(mStr,"_")
				myIcon =  planeOverLoadVoApi:getPartIcon(mTb[1])
				planeOverLoadVoApi:addDeviceSmallIconForReport(myIcon,i,mTb)
			else
				myIcon = CCSprite:createWithSpriteFrameName("writeBg.png")
			end
			if myIcon then
				myIcon:setScale(self.iconSize/myIcon:getContentSize().width)
				myIcon:setPosition(ccp(posX,posY))
				leftBg:addChild(myIcon,2)
			end

			--对方的
			local eStr=enemyData[i+1]
			local enemyIcon
			if eStr and eStr ~= 0 then
				local eTb = Split(eStr,"_")
				enemyIcon =  planeOverLoadVoApi:getPartIcon(eTb[1])
				planeOverLoadVoApi:addDeviceSmallIconForReport(enemyIcon,i,eTb)
			else
				enemyIcon = CCSprite:createWithSpriteFrameName("writeBg.png")
			end
			-- posX=rightBg:getContentSize().width/2+self.iconSize/2+wSpace/2-math.floor((i-1)/3)*(self.iconSize+wSpace)
			posX=rightBg:getContentSize().width/2-self.iconSize/2-wSpace/2+math.floor((i-1)%2)*(self.iconSize+wSpace)
			
			if enemyIcon then
				enemyIcon:setScale(self.iconSize/myIcon:getContentSize().width)
				enemyIcon:setPosition(ccp(posX,posY))
				rightBg:addChild(enemyIcon,2)
			end
		end
		posY=leftBg:getContentSize().height - 10 - 4*(self.iconSize+hSpace) - 16

		local function beStrongCallback()
			G_goToDialog("pl",3,true)
		end
		self:showReportInfoForStrong(leftBg,rightBg,getlocal("report_optimize_planeOlStrong"),myScore,enemyScore,beStrongCallback,posY)
	end
end

--在邮件tv里添加plane数据
function reportBaseShow:addReportPlane(cell,cellHeight)
	if self.report and cell then
		local hCellWidth=G_VisibleSizeWidth-30
		local hCellHeight=self:getPlaneReportHeight()
		if cellHeight then
			hCellHeight=cellHeight
		end
		local planeTitleBg =CCSprite:createWithSpriteFrameName("report_titleBg.png")
	    planeTitleBg:setAnchorPoint(ccp(0,0))
	    local titleBgScaleX = hCellWidth/planeTitleBg:getContentSize().width
	    planeTitleBg:setScaleX(titleBgScaleX)
	    cell:addChild(planeTitleBg,1)
	    planeTitleBg:setPosition(ccp(0,hCellHeight-50))

	    local planeTitleLb=GetTTFLabel(getlocal("plane_infoTitle"),30)
		planeTitleLb:setPosition(getCenterPoint(planeTitleBg))
		planeTitleLb:setScaleX(1/titleBgScaleX)
		planeTitleBg:addChild(planeTitleLb,2)

	    local lineSp=CCSprite:createWithSpriteFrameName("battle_result_line.png")
	    lineSp:setAnchorPoint(ccp(0.5,0.5))
	    lineSp:setPosition(ccp(hCellWidth/2,(hCellHeight-50)/2))
	    lineSp:setScaleX((hCellHeight-75)/lineSp:getContentSize().width)
	    lineSp:setRotation(90)
	    cell:addChild(lineSp,1)

		local ownerPlaneStr=getlocal("plane_emailOwn")
		local enemyPlaneStr=getlocal("plane_emailEnemy")
		local myPlane,myPlaneStrong
		local enemyPlane,enemyPlaneStrong

		local planeTb,planeScoreTb = reportVoApi:getReportPlaneData(self.report.plane,self.isAttacker)
		
		myPlane = planeTb[1]
		enemyPlane = planeTb[2]
		myPlaneStrong = planeScoreTb[1]
		enemyPlaneStrong = planeScoreTb[2]

		local ownerPlaneLb=GetTTFLabelWrap(ownerPlaneStr,24,CCSizeMake(hCellWidth/2-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
		ownerPlaneLb:setAnchorPoint(ccp(0.5,0.5))
		ownerPlaneLb:setPosition(ccp(hCellWidth/4,hCellHeight-85))
		cell:addChild(ownerPlaneLb,2)
		ownerPlaneLb:setColor(G_ColorGreen)

		local enemyPlaneLb=GetTTFLabelWrap(enemyPlaneStr,24,CCSizeMake(hCellWidth/2-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
		enemyPlaneLb:setAnchorPoint(ccp(0.5,0.5))
		enemyPlaneLb:setPosition(ccp(hCellWidth/4*3,hCellHeight-85))
		cell:addChild(enemyPlaneLb,2)
		enemyPlaneLb:setColor(G_ColorRed)

		local myPlaneIcon
	    if myPlane and myPlane ~= 0 then
	        myPlaneIcon = planeVoApi:getPlaneIcon(myPlane,myPlaneStrong)
	    else
	    	myPlaneIcon = planeVoApi:getPlaneIconNull()

	    	local noPlaneLb = GetTTFLabelWrap(getlocal("alliance_scene_info_null"),18,CCSizeMake(myPlaneIcon:getContentSize().width-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
			noPlaneLb:setAnchorPoint(ccp(0.5,0.5))
			noPlaneLb:setPosition(ccp(myPlaneIcon:getContentSize().width/2,45))
			myPlaneIcon:addChild(noPlaneLb,2)
	    end
	    myPlaneIcon:setAnchorPoint(ccp(0.5,0))
	    myPlaneIcon:setPosition(ccp(hCellWidth/4,hCellHeight-345))
	    cell:addChild(myPlaneIcon)
	    
	    local enemyPlaneIcon
	    if enemyPlane and enemyPlane ~= 0 then
	        enemyPlaneIcon = planeVoApi:getPlaneIcon(enemyPlane,enemyPlaneStrong)
	    else
	    	enemyPlaneIcon = planeVoApi:getPlaneIconNull()

	    	local noPlaneLb = GetTTFLabelWrap(getlocal("alliance_scene_info_null"),18,CCSizeMake(enemyPlaneIcon:getContentSize().width-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
			noPlaneLb:setAnchorPoint(ccp(0.5,0.5))
			noPlaneLb:setPosition(ccp(enemyPlaneIcon:getContentSize().width/2,45))
			enemyPlaneIcon:addChild(noPlaneLb,2)
	    end
	    enemyPlaneIcon:setAnchorPoint(ccp(0.5,0))
	    enemyPlaneIcon:setPosition(ccp(hCellWidth/4 * 3,hCellHeight-345))
	    cell:addChild(enemyPlaneIcon)
	end
end

--在邮件tv里添加plane数据
function reportBaseShow:addReportTender(cell,cellHeight)
	if self.report and cell then
		local hCellWidth=G_VisibleSizeWidth-30
		local hCellHeight=self:getReportInfoTenderHeight()
		if cellHeight then
			hCellHeight=cellHeight
		end
		local planeTitleBg =CCSprite:createWithSpriteFrameName("report_titleBg.png")
	    planeTitleBg:setAnchorPoint(ccp(0,0))
	    local titleBgScaleX = hCellWidth/planeTitleBg:getContentSize().width
	    planeTitleBg:setScaleX(titleBgScaleX)
	    cell:addChild(planeTitleBg,1)
	    planeTitleBg:setPosition(ccp(0,hCellHeight-50))

	    local planeTitleLb=GetTTFLabel(getlocal("tender_report_infoTitle"),30)
		planeTitleLb:setPosition(getCenterPoint(planeTitleBg))
		planeTitleLb:setScaleX(1/titleBgScaleX)
		planeTitleBg:addChild(planeTitleLb,2)

	    local lineSp=CCSprite:createWithSpriteFrameName("battle_result_line.png")
	    lineSp:setAnchorPoint(ccp(0.5,0.5))
	    lineSp:setPosition(ccp(hCellWidth/2,(hCellHeight-50)/2))
	    lineSp:setScaleX((hCellHeight-75)/lineSp:getContentSize().width)
	    lineSp:setRotation(90)
	    cell:addChild(lineSp,1)

		local ownerPlaneStr=getlocal("tender_report_myTender")
		local enemyPlaneStr=getlocal("tender_report_enemyTender")
		local ownerPlaneLb=GetTTFLabelWrap(ownerPlaneStr,24,CCSizeMake(hCellWidth/2-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
		ownerPlaneLb:setAnchorPoint(ccp(0.5,0.5))
		ownerPlaneLb:setPosition(ccp(hCellWidth/4,hCellHeight-85))
		cell:addChild(ownerPlaneLb,2)
		ownerPlaneLb:setColor(G_ColorGreen)

		local enemyPlaneLb=GetTTFLabelWrap(enemyPlaneStr,24,CCSizeMake(hCellWidth/2-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
		enemyPlaneLb:setAnchorPoint(ccp(0.5,0.5))
		enemyPlaneLb:setPosition(ccp(hCellWidth/4*3,hCellHeight-85))
		cell:addChild(enemyPlaneLb,2)
		enemyPlaneLb:setColor(G_ColorRed)

		local tenderTmp = {}
		if self.report and self.report.report and self.report.report.d and self.report.report.d.tender then
			tenderTmp = tenderVoApi:formatBattleTender(self.report.report.d.tender)
		end
		local tenderData = {{},{}}
		if self.isAttacker==true or self.isAttacker==nil then
			if tenderTmp[1] then
				tenderData[1] = tenderTmp[1]
			end
			if tenderTmp[2] then
				tenderData[2] = tenderTmp[2]
			end
		else
			if tenderTmp[1] then
				tenderData[2] = tenderTmp[1]
			end
			if tenderTmp[2] then
				tenderData[1] = tenderTmp[2]
			end
		end 

		for k,v in pairs(tenderData) do
			if v.level then
				-- 补给舰等级
				local levelLb=GetTTFLabelWrap(getlocal("world_war_level",{v.level}),G_t11,CCSizeMake(hCellWidth/2-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
				levelLb:setAnchorPoint(ccp(0.5,1))
				levelLb:setPosition(ccp(hCellWidth/4+(k-1)*hCellWidth/2,hCellHeight-105))
				cell:addChild(levelLb,2)

				-- 补给舰强化
				local upgradeLb=GetTTFLabelWrap(getlocal("upgrade").."："..v.upgrade,G_t11,CCSizeMake(hCellWidth/2-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
				upgradeLb:setAnchorPoint(ccp(0.5,1))
				upgradeLb:setPosition(ccp(levelLb:getPositionX(),levelLb:getPositionY()-30))
				cell:addChild(upgradeLb,2)

				if v.key then
					local tenderPropCfg = tenderVoApi:getPropCfg(v.key)
					local iconSp = CCSprite:createWithSpriteFrameName(tenderPropCfg.icon)
			        iconSp:setAnchorPoint(ccp(0,1))
			        iconSp:setPosition(25+(k-1)*hCellWidth/2,upgradeLb:getPositionY()-45)
			        cell:addChild(iconSp,2)

			        local iconBgSp = CCSprite:createWithSpriteFrameName("blueBg.png")
			        iconBgSp:setAnchorPoint(ccp(0.5,0.5))
			        iconBgSp:setPosition(iconSp:getPositionX()+iconSp:getContentSize().width/2,iconSp:getPositionY()-iconSp:getContentSize().height/2)
			        cell:addChild(iconBgSp,1)

			        local nameLb = GetTTFLabelWrap(getlocal(tenderPropCfg.name),G_t11,CCSizeMake(160,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
			        nameLb:setAnchorPoint(ccp(0,1))
			        nameLb:setPosition(iconSp:getPositionX()+iconSp:getContentSize().width+10,iconSp:getPositionY()-5)
			        nameLb:setColor(G_tenderPropColor[tenderPropCfg.color] or G_ColorWhite)
			        cell:addChild(nameLb)

			        local strengLb = GetTTFLabelWrap(getlocal("superEquip_infoStrong",{v.buffStrength}),G_t11,CCSizeMake(160,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
			        strengLb:setAnchorPoint(ccp(0,0))
			        strengLb:setPosition(nameLb:getPositionX(),iconSp:getPositionY()-iconSp:getContentSize().height+5)
			        cell:addChild(strengLb)

			        local skillNameStr = tenderVoApi:getSkillNameAndDesc(v.skill)
			        local skillDescLb = GetTTFLabelWrap(getlocal("skillTab").."："..skillNameStr,G_t11,CCSizeMake(hCellWidth/2-30,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
			        skillDescLb:setAnchorPoint(ccp(0,1))
			        skillDescLb:setPosition(iconSp:getPositionX(),iconSp:getPositionY()-iconSp:getContentSize().height-10)
			        cell:addChild(skillDescLb)
				else
					-- 无补给舰
					local noTenderBuffLb=GetTTFLabelWrap(getlocal("tender_prop_name").."："..getlocal("alliance_info_content"),23,CCSizeMake(hCellWidth/2-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
					noTenderBuffLb:setAnchorPoint(ccp(0.5,0.5))
					noTenderBuffLb:setPosition(ccp(hCellWidth/4+(k-1)*hCellWidth/2,hCellHeight-175))
					cell:addChild(noTenderBuffLb,2)
				end
			else
				-- 无补给舰
				local noTenderLb=GetTTFLabelWrap(getlocal("alliance_info_content"),25,CCSizeMake(hCellWidth/2-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
				noTenderLb:setAnchorPoint(ccp(0.5,0.5))
				noTenderLb:setPosition(ccp(hCellWidth/4+(k-1)*hCellWidth/2,hCellHeight-135))
				cell:addChild(noTenderLb,2)

				-- 无补给舰
				local noTenderBuffLb=GetTTFLabelWrap(getlocal("tender_prop_name").."："..getlocal("alliance_info_content"),23,CCSizeMake(hCellWidth/2-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
				noTenderBuffLb:setAnchorPoint(ccp(0.5,0.5))
				noTenderBuffLb:setPosition(ccp(hCellWidth/4+(k-1)*hCellWidth/2,hCellHeight-195))
				cell:addChild(noTenderBuffLb,2)
			end
		end
	end
end

-- 在邮件tv里添加战争指挥部技能数据
function reportBaseShow:addReportWarDirector(cell,cellHeight)
	if self.report and cell then

		local hCellWidth=G_VisibleSizeWidth-30
		local hCellHeight=self:getReportInfoWarDirectorHeight()
		if cellHeight then
			hCellHeight=cellHeight
		end

		local planeTitleBg =CCSprite:createWithSpriteFrameName("report_titleBg.png")
	    planeTitleBg:setAnchorPoint(ccp(0,0))
	    local titleBgScaleX = hCellWidth/planeTitleBg:getContentSize().width
	    planeTitleBg:setScaleX(titleBgScaleX)
	    cell:addChild(planeTitleBg,1)
	    planeTitleBg:setPosition(ccp(0,hCellHeight-50))

	    local planeTitleLb=GetTTFLabel(getlocal("warDirect_report_infoTitle"),30)
		planeTitleLb:setPosition(getCenterPoint(planeTitleBg))
		planeTitleLb:setScaleX(1/titleBgScaleX)
		planeTitleBg:addChild(planeTitleLb,2)

	    local lineSp=CCSprite:createWithSpriteFrameName("battle_result_line.png")
	    lineSp:setAnchorPoint(ccp(0.5,0.5))
	    lineSp:setPosition(ccp(hCellWidth/2,(hCellHeight-50)/2))
	    lineSp:setScaleX((hCellHeight-75)/lineSp:getContentSize().width)
	    lineSp:setRotation(90)
	    cell:addChild(lineSp,1)

		local ownerPlaneStr=getlocal("warDirect_report_mySkill")
		local enemyPlaneStr=getlocal("warDirect_report_enemySkill")
		local ownerPlaneLb=GetTTFLabelWrap(ownerPlaneStr,24,CCSizeMake(hCellWidth/2-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
		ownerPlaneLb:setAnchorPoint(ccp(0.5,0.5))
		ownerPlaneLb:setPosition(ccp(hCellWidth/4,hCellHeight-85))
		cell:addChild(ownerPlaneLb,2)
		ownerPlaneLb:setColor(G_ColorGreen)

		local enemyPlaneLb=GetTTFLabelWrap(enemyPlaneStr,24,CCSizeMake(hCellWidth/2-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
		enemyPlaneLb:setAnchorPoint(ccp(0.5,0.5))
		enemyPlaneLb:setPosition(ccp(hCellWidth/4*3,hCellHeight-85))
		cell:addChild(enemyPlaneLb,2)
		enemyPlaneLb:setColor(G_ColorRed)

		local myWarSkill,enemyWarSkill = {},{}
		if self.report and self.report.report and self.report.report.d and self.report.report.d.wdir then
			myWarSkill,enemyWarSkill = reportVoApi:getWarDirectorSkillData(self.report.report.d.wdir,self.isAttacker)
		end

		local myWarLvLb = GetTTFLabelWrap(getlocal("warDirect_report_lv",{G_LV()..(myWarSkill[1] or 0)}),G_getLS(22,18),CCSizeMake(hCellWidth/2-20,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
		myWarLvLb:setAnchorPoint(ccp(0,1))
		myWarLvLb:setPosition(15,ownerPlaneLb:getPositionY()-ownerPlaneLb:getContentSize().height/2-25)
		cell:addChild(myWarLvLb,2)

		local enemyWarLvLb = GetTTFLabelWrap(getlocal("warDirect_report_lv",{G_LV()..(enemyWarSkill[1] or 0)}),G_getLS(22,18),CCSizeMake(hCellWidth/2-20,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
		enemyWarLvLb:setAnchorPoint(ccp(0,1))
		enemyWarLvLb:setPosition(20+hCellWidth/2,myWarLvLb:getPositionY())
		cell:addChild(enemyWarLvLb,2)

		

		local mySkillList = myWarSkill[2] or {}
		local mySkillPowerLb = GetTTFLabelWrap(getlocal("warDirect_skillPower",{warDirectorVoApi:getReportWarSkillPower(mySkillList)}),G_getLS(22,18),CCSizeMake(hCellWidth/2-20,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
		mySkillPowerLb:setAnchorPoint(ccp(0,1))
		mySkillPowerLb:setPosition(myWarLvLb:getPositionX(),myWarLvLb:getPositionY()-myWarLvLb:getContentSize().height-20)
		cell:addChild(mySkillPowerLb,2)

		local enemySkillList = enemyWarSkill[2] or {}
		local enemySkillPowerLb = GetTTFLabelWrap(getlocal("warDirect_skillPower",{warDirectorVoApi:getReportWarSkillPower(enemySkillList)}),G_getLS(22,18),CCSizeMake(hCellWidth/2-20,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
		enemySkillPowerLb:setAnchorPoint(ccp(0,1))
		enemySkillPowerLb:setPosition(enemyWarLvLb:getPositionX(),enemyWarLvLb:getPositionY()-enemyWarLvLb:getContentSize().height-20)
		cell:addChild(enemySkillPowerLb,2)
		 
		local iconHeight = 60
		local function addSkillIcon(list,posY,diffX)
			local posX = 10
			for k,v in pairs(list) do
				local iconSp = CCSprite:createWithSpriteFrameName(warDirectorVoApi:getSkillPicName(k))
				iconSp:setAnchorPoint(ccp(0,1))
				iconSp:setPosition(posX+diffX,posY)
				iconSp:setScale(iconHeight/iconSp:getContentSize().height)
				cell:addChild(iconSp,2)

				local skillLvLb = GetTTFLabelWrap(G_LV()..v,G_getLS(22,18),CCSizeMake(iconHeight,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
				skillLvLb:setAnchorPoint(ccp(0.5,1))
				skillLvLb:setPosition(iconSp:getPositionX()+iconSp:getContentSize().height*iconSp:getScale()/2,iconSp:getPositionY()-iconSp:getContentSize().height*iconSp:getScale()-5)
				cell:addChild(skillLvLb,2)

				posX = posX + 71
			end
		end
		addSkillIcon(mySkillList,mySkillPowerLb:getPositionY()-mySkillPowerLb:getContentSize().height-30,0)
		addSkillIcon(enemySkillList,enemySkillPowerLb:getPositionY()-mySkillPowerLb:getContentSize().height-30,hCellWidth/2)

	end
end

-- 在邮件tv里添加AI数据
function reportBaseShow:addReportAI(cell,cellHight)
	if self.report and cell then
		local aiTb, qdTb = {},{}
		if self.report and self.report.aitroops then
			aiTb, qdTb = reportVoApi:getReportAIData(self.report.aitroops,self.isAttacker)
		end

		local myData=aiTb[1]
		local enemyData=aiTb[2]
		local myScore=qdTb[1]
		local enemyScore=qdTb[2]

		local function addAI(bg, posX, posY, data)
			if data and data~=0 then
				local aiVo=aiVo:new(data[1])
				G_addSp(bg, ccp(posX,posY), G_iconBgTb[aiVo.aiCfg.quality], {scale=0.76, anchorCcp=ccp(0,0.5)})
			    G_addSp(bg, ccp(posX,posY), aiVo.icon , {scale=0.76, anchorCcp=ccp(0,0.5)})
			    G_addLb(bg, ccp(posX,posY-35), G_LV()..data[2], 20, {anchorCcp=ccp(0,0), childNum=2})

			    G_addSp(bg, ccp(posX+60,posY+20),  aiVo.defSkillCfg.icon, {scale=0.7, anchorCcp=ccp(0.5,0.5)})
			    G_addSp(bg, ccp(posX+20,posY+20), "ai_redBkg.png" , {scale=0.8, anchorCcp=ccp(0.5,0.5), childNum=2})
			    G_addLb(bg, ccp(posX+20,posY+20), data[4], 18, {scale=0.8, anchorCcp=ccp(0.5,0.5), childNum=3})
			else
				G_addSp(bg, ccp(posX,posY), "writeBg.png", {scale=0.8, anchorCcp=ccp(0,0.5)})
			end
		end

		if cell and myData and enemyData and myScore and enemyScore and cellHight then
			local cellWidth,leftBg,rightBg = self:showReportInfoTitle(cell,getlocal("aiTroops_lb99"),cellHight,true,getlocal("aiTroops_lb100"),getlocal("aiTroops_lb101"))
			local posX,posY
			local wSpace=self.iconSpace
			local hSpace=self.iconSpace
			for i=1,6 do
				-- posX=G_getW(leftBg)/2-self.iconSize/2-wSpace/2+math.floor((i-1)%2)*(self.iconSize+wSpace)-50
				-- posY=G_getH(leftBg)-self.iconSize/2-math.floor((i-1)/2)*(self.iconSize+hSpace) - 50			
				posX=G_getW(leftBg)/2+self.iconSize/2+wSpace/2-math.floor((i-1)/3)*(self.iconSize+wSpace)-50
				posY=G_getH(leftBg)-self.iconSize/2-((i-1)%3)*(self.iconSize+hSpace) - 50
				--我方的
				addAI(leftBg, posX, posY, myData[i])
				--对方的
				-- posX=G_getW(rightBg)/2-self.iconSize/2-wSpace/2+math.floor((i-1)%2)*(self.iconSize+wSpace)
				posX=G_getW(rightBg)/2+self.iconSize/2+wSpace/2-math.floor((i-1)/3)*(self.iconSize+wSpace)-50
				addAI(rightBg, posX, posY, enemyData[i])
			end
			
			-- posY=leftBg:getContentSize().height - 10 - 3*(self.iconSize+hSpace) - 16
			posY=leftBg:getContentSize().height - 50 - 2*(self.iconSize+hSpace) - self.iconSize - 10
			

			local function beStrongCallback()
				G_closeAllCommonDialog()
				AITroopsFleetVoApi:showDialog(3)
			end
			self:showReportInfoForStrong(leftBg,rightBg,getlocal("aiTroops_lb98"),myScore,enemyScore,beStrongCallback,posY-35)
		end
	end
end

-- 在邮件tv里添加精英战舰技能数据
function reportBaseShow:addReportEliteShip(cell,cellHeight)
	if self.report and cell then

		local hCellWidth=G_VisibleSizeWidth-30
		local hCellHeight=self:getReportInfoEliteShipHeight()
		if cellHeight then
			hCellHeight=cellHeight
		end

		local planeTitleBg =CCSprite:createWithSpriteFrameName("report_titleBg.png")
	    planeTitleBg:setAnchorPoint(ccp(0,0))
	    local titleBgScaleX = hCellWidth/planeTitleBg:getContentSize().width
	    planeTitleBg:setScaleX(titleBgScaleX)
	    cell:addChild(planeTitleBg,1)
	    planeTitleBg:setPosition(ccp(0,hCellHeight-50))

	    local planeTitleLb=GetTTFLabel(getlocal("eliteShip_function2"),30)
		planeTitleLb:setPosition(getCenterPoint(planeTitleBg))
		planeTitleLb:setScaleX(1/titleBgScaleX)
		planeTitleBg:addChild(planeTitleLb,2)

	    local lineSp=CCSprite:createWithSpriteFrameName("battle_result_line.png")
	    lineSp:setAnchorPoint(ccp(0.5,0.5))
	    lineSp:setPosition(ccp(hCellWidth/2,(hCellHeight-50)/2))
	    lineSp:setScaleX((hCellHeight-75)/lineSp:getContentSize().width)
	    lineSp:setRotation(90)
	    cell:addChild(lineSp,1)

		local ownerPlaneStr=getlocal("warDirect_report_mySkill")
		local enemyPlaneStr=getlocal("warDirect_report_enemySkill")
		local ownerPlaneLb=GetTTFLabelWrap(ownerPlaneStr,24,CCSizeMake(hCellWidth/2-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
		ownerPlaneLb:setAnchorPoint(ccp(0.5,0.5))
		ownerPlaneLb:setPosition(ccp(hCellWidth/4,hCellHeight-85))
		cell:addChild(ownerPlaneLb,2)
		ownerPlaneLb:setColor(G_ColorGreen)

		local enemyPlaneLb=GetTTFLabelWrap(enemyPlaneStr,24,CCSizeMake(hCellWidth/2-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
		enemyPlaneLb:setAnchorPoint(ccp(0.5,0.5))
		enemyPlaneLb:setPosition(ccp(hCellWidth/4*3,hCellHeight-85))
		cell:addChild(enemyPlaneLb,2)
		enemyPlaneLb:setColor(G_ColorRed)

		local mySkillData,enemySkillData = reportVoApi:getEliteShipSkillData(self.report,self.isAttacker)

		local mySkillPower = eliteShipVoApi:getEliteShipSkillScore(mySkillData)
		local enemySkillPower = eliteShipVoApi:getEliteShipSkillScore(enemySkillData)
		local mySkillPowerLb = GetTTFLabelWrap(getlocal("warDirect_skillPower",{mySkillPower}),G_getLS(22,18),CCSizeMake(hCellWidth/2-20,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
		mySkillPowerLb:setAnchorPoint(ccp(0,1))
		mySkillPowerLb:setPosition(15,ownerPlaneLb:getPositionY()-ownerPlaneLb:getContentSize().height/2-25)
		cell:addChild(mySkillPowerLb,2)

		local enemySkillPowerLb = GetTTFLabelWrap(getlocal("warDirect_skillPower",{enemySkillPower}),G_getLS(22,18),CCSizeMake(hCellWidth/2-20,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
		enemySkillPowerLb:setAnchorPoint(ccp(0,1))
		enemySkillPowerLb:setPosition(20+hCellWidth/2,enemyPlaneLb:getPositionY()-enemyPlaneLb:getContentSize().height/2-25)
		cell:addChild(enemySkillPowerLb,2)
		 
		local iconHeight = 140

		local function addSkillIcon(list,startPosX,startPosY)

			local posX = startPosX
			local posY = startPosY
			for k,v in pairs(list) do

				local iconBgSp = nil
				local nameStr = nil
				if v and v[1] and v[2] then

					iconBgSp = CCSprite:createWithSpriteFrameName("ai_tp_bkg2.jpg")

					local iconSp = CCSprite:createWithSpriteFrameName(eliteShipVoApi:getSkillIconPic(v[1]))
					iconSp:setPosition(getCenterPoint(iconBgSp))
					iconBgSp:addChild(iconSp)

					local skillLvLb = GetTTFLabel(G_LV()..v[2],20)
					skillLvLb:setAnchorPoint(ccp(1,0))
					skillLvLb:setPosition(iconBgSp:getContentSize().height-5,5)
					iconBgSp:addChild(skillLvLb)

					nameStr = eliteShipVoApi:getSkillNameStr(v[1])
				else
					iconBgSp = GraySprite:createWithSpriteFrameName("ai_tp_bkg2.jpg")

					nameStr = getlocal("alliance_info_content")
				end
				iconBgSp:setAnchorPoint(ccp(0,1))
				iconBgSp:setPosition(posX,posY-((k-1)%3)*iconHeight)
				iconBgSp:setScale(0.85)
				cell:addChild(iconBgSp,2)

				local skillNameLb = GetTTFLabelWrap(nameStr,G_getLS(20,16),CCSizeMake(iconHeight,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
				skillNameLb:setAnchorPoint(ccp(0.5,1))
				skillNameLb:setPosition(iconBgSp:getContentSize().width/2,-5)
				skillNameLb:setScale(1/iconBgSp:getScale())
				iconBgSp:addChild(skillNameLb)

				if k==3 then
					posX = posX - iconHeight
				end
			end
		end
		addSkillIcon(mySkillData,20+iconHeight,mySkillPowerLb:getPositionY()-mySkillPowerLb:getContentSize().height-20)
		addSkillIcon(enemySkillData,35+hCellWidth/2+iconHeight,enemySkillPowerLb:getPositionY()-enemySkillPowerLb:getContentSize().height-20)

	end
end

-- 在邮件tv里添加海域科技数据
function reportBaseShow:addReportDomainTech(cell,cellHeight)
	if self.report and cell then

		local hCellWidth=G_VisibleSizeWidth-30
		local hCellHeight=self:getReportInfoDomainTechHeight()
		if cellHeight then
			hCellHeight=cellHeight
		end

		local planeTitleBg =CCSprite:createWithSpriteFrameName("report_titleBg.png")
	    planeTitleBg:setAnchorPoint(ccp(0,0))
	    local titleBgScaleX = hCellWidth/planeTitleBg:getContentSize().width
	    planeTitleBg:setScaleX(titleBgScaleX)
	    cell:addChild(planeTitleBg,1)
	    planeTitleBg:setPosition(ccp(0,hCellHeight-50))

	    local planeTitleLb=GetTTFLabel(getlocal("domainTech_person"),30)
		planeTitleLb:setPosition(getCenterPoint(planeTitleBg))
		planeTitleLb:setScaleX(1/titleBgScaleX)
		planeTitleBg:addChild(planeTitleLb,2)

	    local lineSp=CCSprite:createWithSpriteFrameName("battle_result_line.png")
	    lineSp:setAnchorPoint(ccp(0.5,0.5))
	    lineSp:setPosition(ccp(hCellWidth/2,(hCellHeight-50)/2))
	    lineSp:setScaleX((hCellHeight-75)/lineSp:getContentSize().width)
	    lineSp:setRotation(90)
	    cell:addChild(lineSp,1)

		local ownerPlaneStr=getlocal("domainTech_mySelf")
		local enemyPlaneStr=getlocal("domainTech_enemy")
		local ownerPlaneLb=GetTTFLabelWrap(ownerPlaneStr,24,CCSizeMake(hCellWidth/2-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
		ownerPlaneLb:setAnchorPoint(ccp(0.5,0.5))
		ownerPlaneLb:setPosition(ccp(hCellWidth/4,hCellHeight-85))
		cell:addChild(ownerPlaneLb,2)
		ownerPlaneLb:setColor(G_ColorGreen)

		local enemyPlaneLb=GetTTFLabelWrap(enemyPlaneStr,24,CCSizeMake(hCellWidth/2-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
		enemyPlaneLb:setAnchorPoint(ccp(0.5,0.5))
		enemyPlaneLb:setPosition(ccp(hCellWidth/4*3,hCellHeight-85))
		cell:addChild(enemyPlaneLb,2)
		enemyPlaneLb:setColor(G_ColorRed)

		local myScore1,enemyScore1 = reportVoApi:getDomainTechData(self.report,self.isAttacker,2)

		local myScore1Lb = GetTTFLabelWrap(getlocal("domainTech_reportScore1",{myScore1}),G_getLS(22,18),CCSizeMake(hCellWidth/2-20,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
		myScore1Lb:setAnchorPoint(ccp(0,1))
		myScore1Lb:setPosition(15,ownerPlaneLb:getPositionY()-ownerPlaneLb:getContentSize().height/2-25)
		cell:addChild(myScore1Lb,2)

		local enemyScore1Lb = GetTTFLabelWrap(getlocal("domainTech_reportScore1",{enemyScore1}),G_getLS(22,18),CCSizeMake(hCellWidth/2-20,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
		enemyScore1Lb:setAnchorPoint(ccp(0,1))
		enemyScore1Lb:setPosition(20+hCellWidth/2,enemyPlaneLb:getPositionY()-enemyPlaneLb:getContentSize().height/2-25)
		cell:addChild(enemyScore1Lb,2)

		local myScore2,enemyScore2 = reportVoApi:getDomainTechData(self.report,self.isAttacker,3)

		local myScore2Lb = GetTTFLabelWrap(getlocal("domainTech_reportScore2",{myScore2}),G_getLS(22,18),CCSizeMake(hCellWidth/2-20,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
		myScore2Lb:setAnchorPoint(ccp(0,1))
		myScore2Lb:setPosition(myScore1Lb:getPositionX(),myScore1Lb:getPositionY()-myScore1Lb:getContentSize().height/2-25)
		cell:addChild(myScore2Lb,2)

		local enemyScore2Lb = GetTTFLabelWrap(getlocal("domainTech_reportScore2",{enemyScore2}),G_getLS(22,18),CCSizeMake(hCellWidth/2-20,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
		enemyScore2Lb:setAnchorPoint(ccp(0,1))
		enemyScore2Lb:setPosition(enemyScore1Lb:getPositionX(),enemyScore1Lb:getPositionY()-enemyScore1Lb:getContentSize().height/2-25)
		cell:addChild(enemyScore2Lb,2)
		 
		local iconHeight = 140
		local myEquipData,enemyEquipData = reportVoApi:getDomainTechData(self.report,self.isAttacker,4)

		local function addSkillIcon(list,startPosX,startPosY)

			local posX = startPosX
			local posY = startPosY
			for k,v in pairs(list) do

				local iconBgSp = nil
				local nameStr = nil
				if v and v[1] and v[2] then

					iconBgSp = CCSprite:createWithSpriteFrameName("domainTech_equipBg.png")

					local iconSp = domainTechVoApi:getIconSp(v[1],nil,nil,k)
					iconSp:setPosition(getCenterPoint(iconBgSp))
					iconBgSp:addChild(iconSp)

					local skillLvLb = GetTTFLabel(G_LV()..v[2],20)
					skillLvLb:setAnchorPoint(ccp(1,0))
					skillLvLb:setPosition(iconBgSp:getContentSize().height-5,5)
					iconBgSp:addChild(skillLvLb)

					nameStr = domainTechVoApi:getTechNameStr(v[1])
				else
					iconBgSp = GraySprite:createWithSpriteFrameName("domainTech_equipBg.png")

					nameStr = getlocal("alliance_info_content")
				end
				iconBgSp:setAnchorPoint(ccp(0,1))
				iconBgSp:setPosition(posX,posY-((k-1)%3)*iconHeight)
				iconBgSp:setScale(0.85)
				cell:addChild(iconBgSp,2)

				local skillNameLb = GetTTFLabelWrap(nameStr,G_getLS(20,16),CCSizeMake(iconHeight,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
				skillNameLb:setAnchorPoint(ccp(0.5,1))
				skillNameLb:setPosition(iconBgSp:getContentSize().width/2,-5)
				skillNameLb:setScale(1/iconBgSp:getScale())
				iconBgSp:addChild(skillNameLb)

				if k==3 then
					posX = posX - iconHeight
				end
			end
		end
		addSkillIcon(myEquipData,20+iconHeight,myScore2Lb:getPositionY()-myScore2Lb:getContentSize().height-20)
		addSkillIcon(enemyEquipData,35+hCellWidth/2+iconHeight,enemyScore2Lb:getPositionY()-enemyScore2Lb:getContentSize().height-20)
	end
end

-- 在邮件tv里添加配件反应堆数据
function reportBaseShow:addReportReactor(cell,cellHeight)
	if self.report and cell then

		local hCellWidth=G_VisibleSizeWidth-30
		local hCellHeight=self:getReportInfoEliteShipHeight()
		if cellHeight then
			hCellHeight=cellHeight
		end

		local planeTitleBg =CCSprite:createWithSpriteFrameName("report_titleBg.png")
	    planeTitleBg:setAnchorPoint(ccp(0,0))
	    local titleBgScaleX = hCellWidth/planeTitleBg:getContentSize().width
	    planeTitleBg:setScaleX(titleBgScaleX)
	    cell:addChild(planeTitleBg,1)
	    planeTitleBg:setPosition(ccp(0,hCellHeight-50))

	    local planeTitleLb=GetTTFLabel(getlocal("reactor_name"),30)
		planeTitleLb:setPosition(getCenterPoint(planeTitleBg))
		planeTitleLb:setScaleX(1/titleBgScaleX)
		planeTitleBg:addChild(planeTitleLb,2)

	    local lineSp=CCSprite:createWithSpriteFrameName("battle_result_line.png")
	    lineSp:setAnchorPoint(ccp(0.5,0.5))
	    lineSp:setPosition(ccp(hCellWidth/2,(hCellHeight-50)/2))
	    lineSp:setScaleX((hCellHeight-75)/lineSp:getContentSize().width)
	    lineSp:setRotation(90)
	    cell:addChild(lineSp,1)

		local ownerPlaneStr=getlocal("domainTech_mySelf")
		local enemyPlaneStr=getlocal("domainTech_enemy")
		local ownerPlaneLb=GetTTFLabelWrap(ownerPlaneStr,24,CCSizeMake(hCellWidth/2-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
		ownerPlaneLb:setAnchorPoint(ccp(0.5,0.5))
		ownerPlaneLb:setPosition(ccp(hCellWidth/4,hCellHeight-85))
		cell:addChild(ownerPlaneLb,2)
		ownerPlaneLb:setColor(G_ColorGreen)

		local enemyPlaneLb=GetTTFLabelWrap(enemyPlaneStr,24,CCSizeMake(hCellWidth/2-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
		enemyPlaneLb:setAnchorPoint(ccp(0.5,0.5))
		enemyPlaneLb:setPosition(ccp(hCellWidth/4*3,hCellHeight-85))
		cell:addChild(enemyPlaneLb,2)
		enemyPlaneLb:setColor(G_ColorRed)

		local myPower,enemyPower = reportVoApi:getReactorPowerData(self.report,self.isAttacker)

		local mySkillPowerLb = GetTTFLabelWrap(getlocal("reactor_power",{FormatNumber(myPower)}),G_getLS(22,18),CCSizeMake(hCellWidth/2-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
		mySkillPowerLb:setAnchorPoint(ccp(0.5,0.5))
		mySkillPowerLb:setPosition(ownerPlaneLb:getPositionX(),ownerPlaneLb:getPositionY()-ownerPlaneLb:getContentSize().height/2-50)
		cell:addChild(mySkillPowerLb,2)

		local enemySkillPowerLb = GetTTFLabelWrap(getlocal("reactor_power",{FormatNumber(enemyPower)}),G_getLS(22,18),CCSizeMake(hCellWidth/2-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
		enemySkillPowerLb:setAnchorPoint(ccp(0.5,0.5))
		enemySkillPowerLb:setPosition(enemyPlaneLb:getPositionX(),enemyPlaneLb:getPositionY()-enemyPlaneLb:getContentSize().height/2-50)
		cell:addChild(enemySkillPowerLb,2)
	end
end

-- 飞艇信息对比
function reportBaseShow:addReportAirShip(cell,cellHeight)
	if self.report and cell then

		local hCellWidth=G_VisibleSizeWidth-30
		local hCellHeight=self:getReportInfoAirShipHeight()
		if cellHeight then
			hCellHeight=cellHeight
		end

		local planeTitleBg =CCSprite:createWithSpriteFrameName("report_titleBg.png")
	    planeTitleBg:setAnchorPoint(ccp(0,0))
	    local titleBgScaleX = hCellWidth/planeTitleBg:getContentSize().width
	    planeTitleBg:setScaleX(titleBgScaleX)
	    cell:addChild(planeTitleBg,1)
	    planeTitleBg:setPosition(ccp(0,hCellHeight-50))

	    local planeTitleLb=GetTTFLabel(getlocal("warAirShip_report_detailTitle"),30)
		planeTitleLb:setPosition(getCenterPoint(planeTitleBg))
		planeTitleLb:setScaleX(1/titleBgScaleX)
		planeTitleBg:addChild(planeTitleLb,2)

		local lineSp=CCSprite:createWithSpriteFrameName("battle_result_line.png")
	    lineSp:setAnchorPoint(ccp(0.5,0.5))
	    lineSp:setPosition(ccp(hCellWidth/2,(hCellHeight-50)/2))
	    lineSp:setScaleX((hCellHeight-75)/lineSp:getContentSize().width)
	    lineSp:setRotation(90)
	    cell:addChild(lineSp,1)

		local asData1, asData2 = reportVoApi:getAirShipBattleData(self.report,self.isAttacker)
		local myAID, enemyAID = asData1[1], asData2[1]
		local mySkinId, enemySkinID
		if asData1[2] and asData1[2] ~= "" then
			mySkinId = asData1[2]
		end
		if asData2[2] and asData2[2] ~= "" then
			enemySkinID = asData2[2]
		end

		-- 飞艇名字
		local myASNameStr = myAID and warAirShipVoApi:getAirShipName(myAID) or getlocal("warAirShip_noAirShip_title")
		local enemyASNameStr = enemyAID and warAirShipVoApi:getAirShipName(enemyAID) or getlocal("warAirShip_noAirShip_title")
		local myAsLb = G_addWrapLb(cell, ccp(hCellWidth/4, hCellHeight-85), myASNameStr, G_getLS(24, 20), hCellWidth/2-20, {anchorCcp=ccp(0.5, 0.5), lbType="center", fColor=G_ColorGreen, childNum=2})
		local enemyAsLb = G_addWrapLb(cell, ccp(hCellWidth/4*3, hCellHeight-85), enemyASNameStr, G_getLS(24, 20), hCellWidth/2-20, {anchorCcp=ccp(0.5, 0.5), lbType="center", fColor=G_ColorRed, childNum=2})

		-- 飞艇图标
		local shipSpPosY = hCellHeight/2
		if myAID ~= nil then
			-- local airshipSp = G_showAirShip(myAID, nil, true)
			local airshipSp = G_showAirShip(myAID, nil, true, nil, nil, nil, nil, {useParam=true, skinId=mySkinId})
			airshipSp:setScale(160/G_getH(airshipSp))
			airshipSp:setAnchorPoint(ccp(0.5, 0.5))
			airshipSp:setPosition(myAsLb:getPositionX(), shipSpPosY)
			cell:addChild(airshipSp, 2)
		else
			G_addSp_noPlist(cell, "public/warAirShip/warAirShip_report_temp.jpg", ccp(myAsLb:getPositionX(), shipSpPosY), {anchorCcp=ccp(0.5, 0.5), childNum=2})
		end

		if enemyAID ~= nil then
			-- local airshipSp = G_showAirShip(enemyAID, nil, true)
			local airshipSp = G_showAirShip(enemyAID, nil, true, nil, nil, nil, nil, {useParam=true, skinId=enemySkinID})
			airshipSp:setScale(160/G_getH(airshipSp))
			airshipSp:setAnchorPoint(ccp(0.5, 0.5))
			airshipSp:setPosition(enemyAsLb:getPositionX(), shipSpPosY)
			cell:addChild(airshipSp, 2)
		else
			G_addSp_noPlist(cell, "public/warAirShip/warAirShip_report_temp.jpg", ccp(enemyAsLb:getPositionX(), shipSpPosY), {anchorCcp=ccp(0.5, 0.5), childNum=2})
		end

		-- 总强度值
		local asScore1 = asData1[6] or 0
		local asScore2 = asData2[6] or 0
		local strengthLbPosY = 90
		G_addLb(cell, ccp(hCellWidth/4, strengthLbPosY), getlocal("tactical_total_strong", {asScore1}), G_getLS(22,18), {anchorCcp=ccp(0.5, 0.5)})
		G_addLb(cell, ccp(hCellWidth/4*3, strengthLbPosY), getlocal("tactical_total_strong", {asScore2}), G_getLS(22,18), {anchorCcp=ccp(0.5, 0.5)})

		-- 飞艇技能
		local mySkillTb = {}
		local enemySkillTb = {}
		if myAID ~= nil then
			local talentInfo = asData1[5] -- 天赋技能
			mySkillTb[1]={sid=talentInfo[1], level=talentInfo[2], cfg=warAirShipVoApi:getCfg("talent")[talentInfo[1]]}
			local weaponInfo = asData1[4] -- 飞艇武器
			for k,v in pairs(weaponInfo) do
				if v and v[1] then
					local data = {sid=v[1], level=v[2], cfg=warAirShipVoApi:getCfg("skill")[v[1]]}
					table.insert(mySkillTb, data)
				end
			end
		end

		if enemyAID ~= nil then
			local talentInfo = asData2[5] -- 天赋技能
			enemySkillTb[1]={sid=talentInfo[1], level=talentInfo[2], cfg=warAirShipVoApi:getCfg("talent")[talentInfo[1]]}
			local weaponInfo = asData2[4] -- 飞艇武器
			for k,v in pairs(weaponInfo) do
				if v and v[1] then
					local data = {sid=v[1], level=v[2], cfg=warAirShipVoApi:getCfg("skill")[v[1]]}
					table.insert(enemySkillTb, data)
				end
			end
		end

		local function addSkillIcon(parent, skillTb, totalW, posX)
			local iconBkg=G_addScale9Sp(parent, ccp(posX, 0), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(totalW, 80), {anchorCcp=ccp(0,0), childNum=2} )
			iconBkg:setOpacity(0)
			local sx=30

			if SizeOfTable(skillTb) > 0 then
				local quality=skillTb[1].cfg.quality
				local bgScale = 0.5
				local iconInterval = 60
				local skillBkg=G_addSp(iconBkg, ccp(sx, G_getH(iconBkg)/2), G_iconBkg_new_tb[quality], {anchorCcp=ccp(0.5,0.5), scale=bgScale})
				local skillIcon=G_addSp(skillBkg, G_getC(skillBkg), "warAirShip_hx_icon_"..skillTb[1].sid..".png", {anchorCcp=ccp(0.5,0.5)})
		
				sx=sx+iconInterval
				for i=1, 4 do
					local sy = G_getH(iconBkg)/2
					local ssx=(i-1)*iconInterval+sx
					local skillInfo=skillTb[i+1]
		
					local bgStr = "iconBg_gray.png"
					if skillInfo then
						local skillCfg = warAirShipVoApi:getCfgByPid(skillInfo.sid)
						bgStr = G_iconBkg_new_tb[skillCfg.quality]
					end
					local bgSp=G_addSp(iconBkg, ccp(ssx,sy), bgStr, {anchorCcp=ccp(0.5, 0.5), scale=bgScale})
					if skillInfo then
						G_addSp(iconBkg, ccp(ssx, sy), warAirShipStrengApi:getHxIconPic(skillInfo.sid), {anchorCcp=ccp(0.5,0.5), scale=0.6})
					end
		
				end
			else
				G_addLb(iconBkg, getCenterPoint(iconBkg), getlocal("airship_lb_equipNoSkill"), G_getLS(20,18), {anchorCcp=ccp(0.5,0.5)})
			end
		end

		local skillIconY = hCellHeight - 400
		addSkillIcon(cell, mySkillTb, hCellWidth/2, 0)
		addSkillIcon(cell, enemySkillTb, hCellWidth/2, hCellWidth/2)
	end
end

-- 机甲信息对比
function reportBaseShow:addReportMecha(cell,cellHeight)
	if self.report and cell then
		print("self.report.type----->",self.report.type)
		local hCellWidth=G_VisibleSizeWidth-30
		local hCellHeight=self:getReportInfoMechaHeight()
		if cellHeight then
			hCellHeight=cellHeight
		end

		local planeTitleBg =CCSprite:createWithSpriteFrameName("report_titleBg.png")
	    planeTitleBg:setAnchorPoint(ccp(0,0))
	    local titleBgScaleX = hCellWidth/planeTitleBg:getContentSize().width
	    planeTitleBg:setScaleX(titleBgScaleX)
	    cell:addChild(planeTitleBg,1)
	    planeTitleBg:setPosition(ccp(0,hCellHeight-50))

	    local planeTitleLb=GetTTFLabel(getlocal("mecha_report_title"),30)
		planeTitleLb:setPosition(getCenterPoint(planeTitleBg))
		planeTitleLb:setScaleX(1/titleBgScaleX)
		planeTitleBg:addChild(planeTitleLb,2)

		local lineSp=CCSprite:createWithSpriteFrameName("battle_result_line.png")
	    lineSp:setAnchorPoint(ccp(0.5,0.5))
	    lineSp:setPosition(ccp(hCellWidth/2,(hCellHeight-50)/2))
	    lineSp:setScaleX((hCellHeight-75)/lineSp:getContentSize().width)
	    lineSp:setRotation(90)
	    cell:addChild(lineSp,1)

		local asData1, asData2 = reportVoApi:getMechaInfoData(self.report,self.isAttacker)
		local myAID, enemyAID = asData1[1], asData2[1]

		-- 名字
		local myASNameStr = myAID and mechaVoApi:getMechaNameStr(myAID) or getlocal("mecha_noEquip_title")
		local enemyASNameStr = enemyAID and mechaVoApi:getMechaNameStr(enemyAID) or getlocal("mecha_noEquip_title")
		local myAsLb = G_addWrapLb(cell, ccp(hCellWidth/4, hCellHeight-72), myASNameStr, G_getLS(24, 20), hCellWidth/2-20, {anchorCcp=ccp(0.5, 0.5), lbType="center", fColor=G_ColorGreen, childNum=2})
		local enemyAsLb = G_addWrapLb(cell, ccp(hCellWidth/4*3, hCellHeight-72), enemyASNameStr, G_getLS(24, 20), hCellWidth/2-20, {anchorCcp=ccp(0.5, 0.5), lbType="center", fColor=G_ColorRed, childNum=2})

		-- 图标
		local shipSpPosY = hCellHeight/2
		if myAID ~= nil then
			G_addSp(cell, ccp(myAsLb:getPositionX(),hCellHeight-95), "mecha_report_pic_"..myAID..".png", {noTouch=true, anchorCcp=ccp(0.5,1), childNum=2})
		else
			G_addSp(cell, ccp(myAsLb:getPositionX(),hCellHeight-95), "mecha_report_pic_0.png", {noTouch=true, anchorCcp=ccp(0.5,1), childNum=2})
		end

		if enemyAID ~= nil then
			G_addSp(cell, ccp(enemyAsLb:getPositionX(),hCellHeight-95), "mecha_report_pic_"..enemyAID..".png", {noTouch=true, anchorCcp=ccp(0.5,1), childNum=2})
		else
			G_addSp(cell, ccp(enemyAsLb:getPositionX(),hCellHeight-95), "mecha_report_pic_0.png", {noTouch=true, anchorCcp=ccp(0.5,1), childNum=2})
		end

		-- 总强度值
		local asScore1 = asData1[2] or 0
		local asScore2 = asData2[2] or 0
		local strengthLbPosY = 85
		G_addLb(cell, ccp(hCellWidth/4, strengthLbPosY), getlocal("tactical_total_strong", {asScore1}), G_getLS(22,18), {anchorCcp=ccp(0.5, 0.5)})
		G_addLb(cell, ccp(hCellWidth/4*3, strengthLbPosY), getlocal("tactical_total_strong", {asScore2}), G_getLS(22,18), {anchorCcp=ccp(0.5, 0.5)})

		-- 核心芯片
		local myCpuBgSp = G_addSp(cell, ccp(myAsLb:getPositionX()+293/2,hCellHeight-95-165), "mecha_report_cpuBg.png", {noTouch=true, anchorCcp=ccp(1,0), childNum=3})
		mechaVoApi:getPlanCpuColorGroupForReport(asData1[3], myCpuBgSp, ccp(G_getW(myCpuBgSp)/2,G_getH(myCpuBgSp)/2), ccp(0.5,0.5), 1)

		local enemyCpuBgSp = G_addSp(cell, ccp(enemyAsLb:getPositionX()+293/2,hCellHeight-95-165), "mecha_report_cpuBg.png", {noTouch=true, anchorCcp=ccp(1,0), childNum=3})
		mechaVoApi:getPlanCpuColorGroupForReport(asData2[3], enemyCpuBgSp, ccp(G_getW(enemyCpuBgSp)/2,G_getH(enemyCpuBgSp)/2), ccp(0.5,0.5), 1)

		-- -- 技能
		-- local mySkillTb = {}
		-- local enemySkillTb = {}
		-- if myAID ~= nil then
		-- 	local talentInfo = asData1[5] -- 天赋技能
		-- 	mySkillTb[1]={sid=talentInfo[1], level=talentInfo[2], cfg=warAirShipVoApi:getCfg("talent")[talentInfo[1]]}
		-- 	local weaponInfo = asData1[4] -- 飞艇武器
		-- 	for k,v in pairs(weaponInfo) do
		-- 		if v and v[1] then
		-- 			local data = {sid=v[1], level=v[2], cfg=warAirShipVoApi:getCfg("skill")[v[1]]}
		-- 			table.insert(mySkillTb, data)
		-- 		end
		-- 	end
		-- end

		-- if enemyAID ~= nil then
		-- 	local talentInfo = asData2[5] -- 天赋技能
		-- 	enemySkillTb[1]={sid=talentInfo[1], level=talentInfo[2], cfg=warAirShipVoApi:getCfg("talent")[talentInfo[1]]}
		-- 	local weaponInfo = asData2[4] -- 飞艇武器
		-- 	for k,v in pairs(weaponInfo) do
		-- 		if v and v[1] then
		-- 			local data = {sid=v[1], level=v[2], cfg=warAirShipVoApi:getCfg("skill")[v[1]]}
		-- 			table.insert(enemySkillTb, data)
		-- 		end
		-- 	end
		-- end

		-- local function addSkillIcon(parent, skillTb, totalW, posX)
		-- 	local iconBkg=G_addScale9Sp(parent, ccp(posX, 0), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(totalW, 80), {anchorCcp=ccp(0,0), childNum=2} )
		-- 	iconBkg:setOpacity(0)
		-- 	local sx=30

		-- 	if SizeOfTable(skillTb) > 0 then
		-- 		local quality=skillTb[1].cfg.quality
		-- 		local bgScale = 0.5
		-- 		local iconInterval = 60
		-- 		local skillBkg=G_addSp(iconBkg, ccp(sx, G_getH(iconBkg)/2), G_iconBkg_new_tb[quality], {anchorCcp=ccp(0.5,0.5), scale=bgScale})
		-- 		local skillIcon=G_addSp(skillBkg, G_getC(skillBkg), "warAirShip_hx_icon_"..skillTb[1].sid..".png", {anchorCcp=ccp(0.5,0.5)})
		
		-- 		sx=sx+iconInterval
		-- 		for i=1, 4 do
		-- 			local sy = G_getH(iconBkg)/2
		-- 			local ssx=(i-1)*iconInterval+sx
		-- 			local skillInfo=skillTb[i+1]
		
		-- 			local bgStr = "iconBg_gray.png"
		-- 			if skillInfo then
		-- 				local skillCfg = warAirShipVoApi:getCfgByPid(skillInfo.sid)
		-- 				bgStr = G_iconBkg_new_tb[skillCfg.quality]
		-- 			end
		-- 			local bgSp=G_addSp(iconBkg, ccp(ssx,sy), bgStr, {anchorCcp=ccp(0.5, 0.5), scale=bgScale})
		-- 			if skillInfo then
		-- 				G_addSp(iconBkg, ccp(ssx, sy), warAirShipStrengApi:getHxIconPic(skillInfo.sid), {anchorCcp=ccp(0.5,0.5), scale=0.6})
		-- 			end
		
		-- 		end
		-- 	else
		-- 		G_addLb(iconBkg, getCenterPoint(iconBkg), getlocal("airship_lb_equipNoSkill"), G_getLS(20,18), {anchorCcp=ccp(0.5,0.5)})
		-- 	end
		-- end

		-- local skillIconY = hCellHeight - 400
		-- addSkillIcon(cell, mySkillTb, hCellWidth/2, 0)
		-- addSkillIcon(cell, enemySkillTb, hCellWidth/2, hCellWidth/2)
	end
end

-- 船坞改造武器对比
function reportBaseShow:addReportDockRefit(cell,cellHeight)
	if self.report and cell then
		print("self.report.type----->",self.report.type)
		local hCellWidth=G_VisibleSizeWidth-30
		local hCellHeight=self:getReportInfoDockRefitHeight()
		if cellHeight then
			hCellHeight=cellHeight
		end

		local planeTitleBg =CCSprite:createWithSpriteFrameName("report_titleBg.png")
	    planeTitleBg:setAnchorPoint(ccp(0,0))
	    local titleBgScaleX = hCellWidth/planeTitleBg:getContentSize().width
	    planeTitleBg:setScaleX(titleBgScaleX)
	    cell:addChild(planeTitleBg,1)
	    planeTitleBg:setPosition(ccp(0,hCellHeight-50))

	    local planeTitleLb=GetTTFLabel(getlocal("dockRefit_report_title"),30)
		planeTitleLb:setPosition(getCenterPoint(planeTitleBg))
		planeTitleLb:setScaleX(1/titleBgScaleX)
		planeTitleBg:addChild(planeTitleLb,2)

		local lineSp=CCSprite:createWithSpriteFrameName("battle_result_line.png")
	    lineSp:setAnchorPoint(ccp(0.5,0.5))
	    lineSp:setPosition(ccp(hCellWidth/2,(hCellHeight-50)/2))
	    lineSp:setScaleX((hCellHeight-75)/lineSp:getContentSize().width)
	    lineSp:setRotation(90)
	    cell:addChild(lineSp,1)

		local asData1, asData2 = reportVoApi:getDockRefitInfoData(self.report,self.isAttacker)
		local myAID, enemyAID = asData1[1], asData2[1]

		local myAsLb = G_addWrapLb(cell, ccp(hCellWidth/4, hCellHeight-72), getlocal("dockRefit_report_weapon1"), G_getLS(24, 20), hCellWidth/2-20, {anchorCcp=ccp(0.5, 0.5), lbType="center", fColor=G_ColorGreen, childNum=2})
		local enemyAsLb = G_addWrapLb(cell, ccp(hCellWidth/4*3, hCellHeight-72), getlocal("dockRefit_report_weapon1"), G_getLS(24, 20), hCellWidth/2-20, {anchorCcp=ccp(0.5, 0.5), lbType="center", fColor=G_ColorRed, childNum=2})

		-- 图标
		local shipSpPosY = hCellHeight - 105
		local equipNum = dockRefitVoApi:getCfg("equipNums")
		for i = 1, equipNum, 1 do
			local pos = ccp(i%2==1 and 75 or 215,shipSpPosY-120*math.floor((i-1)/2))
			if myAID and myAID[i] and type(myAID[i]) == "table" then
				local wData = {}
				wData.key = myAID[i][1]
				wData.lv = myAID[i][2]
				wData.bulletKeyList = myAID[i][3]
				local iconSp = dockRefitVoApi:getWeaponIcon(wData.key,{wData=wData,callFun=function()end})
				iconSp:setAnchorPoint(ccp(0.5,1))
				iconSp:setPosition(pos)
				cell:addChild(iconSp, 2)
			else
				G_addSp(cell, pos, "dockRefit_reportIconBg.png", {noTouch=true, anchorCcp=ccp(0.5,1), childNum=2})
			end
			pos = ccp(G_SW/2 + (i%2==1 and 75 or 215),shipSpPosY-120*math.floor((i-1)/2))
			if enemyAID and enemyAID[i] and type(enemyAID[i]) == "table" then
				local wData = {}
				wData.key = enemyAID[i][1]
				wData.lv = enemyAID[i][2]
				wData.bulletKeyList = enemyAID[i][3]
				local iconSp = dockRefitVoApi:getWeaponIcon(wData.key,{wData=wData,callFun=function()end})
				iconSp:setAnchorPoint(ccp(0.5,1))
				iconSp:setPosition(pos)
				cell:addChild(iconSp, 2)
			else
				G_addSp(cell, pos, "dockRefit_reportIconBg.png", {noTouch=true, anchorCcp=ccp(0.5,1), childNum=2})
			end
		end

		-- 总强度值
		local asScore1 = asData1[2] or 0
		local asScore2 = asData2[2] or 0
		local strengthLbPosY = 20
		G_addLb(cell, ccp(hCellWidth/4, strengthLbPosY), getlocal("tactical_total_strong", {asScore1}), G_getLS(22,18), {anchorCcp=ccp(0.5, 0.5)})
		G_addLb(cell, ccp(hCellWidth/4*3, strengthLbPosY), getlocal("tactical_total_strong", {asScore2}), G_getLS(22,18), {anchorCcp=ccp(0.5, 0.5)})
	end
end

--舰队编制
function reportBaseShow:addReportShipFormation(cell,cellHeight)
	if self.report and cell then
		print("self.report.type----->",self.report.type)
		local hCellWidth=G_VisibleSizeWidth-30
		local hCellHeight=self:getReportInfoDockRefitHeight()
		if cellHeight then
			hCellHeight=cellHeight
		end

		local planeTitleBg =CCSprite:createWithSpriteFrameName("report_titleBg.png")
	    planeTitleBg:setAnchorPoint(ccp(0,0))
	    local titleBgScaleX = hCellWidth/planeTitleBg:getContentSize().width
	    planeTitleBg:setScaleX(titleBgScaleX)
	    cell:addChild(planeTitleBg,1)
	    planeTitleBg:setPosition(ccp(0,hCellHeight-50))

	    local planeTitleLb=GetTTFLabel(getlocal("shipFormation_report_title"),30)
		planeTitleLb:setPosition(getCenterPoint(planeTitleBg))
		planeTitleLb:setScaleX(1/titleBgScaleX)
		planeTitleBg:addChild(planeTitleLb,2)

		local lineSp=CCSprite:createWithSpriteFrameName("battle_result_line.png")
	    lineSp:setAnchorPoint(ccp(0.5,0.5))
	    lineSp:setPosition(ccp(hCellWidth/2,(hCellHeight-50)/2))
	    lineSp:setScaleX((hCellHeight-75)/lineSp:getContentSize().width)
	    lineSp:setRotation(90)
	    cell:addChild(lineSp,1)

		local asData1, asData2 = reportVoApi:getShipFormationInfoData(self.report,self.isAttacker)
		local myAID, enemyAID = asData1[1], asData2[1]
		local myAsLb = G_addWrapLb(cell, ccp(hCellWidth/4, hCellHeight-72), getlocal("shipformation_report_weapon1"), G_getLS(24, 20), hCellWidth/2-20, {anchorCcp=ccp(0.5, 0.5), lbType="center", fColor=G_ColorGreen, childNum=2})
		local enemyAsLb = G_addWrapLb(cell, ccp(hCellWidth/4*3, hCellHeight-72), getlocal("shipformation_report_weapon2"), G_getLS(24, 20), hCellWidth/2-20, {anchorCcp=ccp(0.5, 0.5), lbType="center", fColor=G_ColorRed, childNum=2})

		-- 图标
		local shipSpPosY = hCellHeight - 95
		local equipNum = shipFormationVoApi:getShipNum()
		for i = 1, equipNum, 1 do
			local pos = ccp(i%2==1 and 75 or 215,shipSpPosY-125*math.floor((i-1)/2))
			if myAID and myAID[i] ~= 0 then
				local tid = myAID[i]
				local img = shipFormationVoApi:getReportShipPic(i,tid)
				G_addSp(cell, pos, img, {noTouch=true, anchorCcp=ccp(0.5,1), childNum=2})
			else
				G_addSp(cell, pos, "ship_fm_reportIconBg.png", {noTouch=true, anchorCcp=ccp(0.5,1), childNum=2})
			end
			pos = ccp(G_SW/2 + (i%2==1 and 75 or 215),shipSpPosY-125*math.floor((i-1)/2))
			if enemyAID and enemyAID[i] ~= 0 then
				local tid = enemyAID[i]
				local img = shipFormationVoApi:getReportShipPic(i,tid)
				G_addSp(cell, pos, img, {noTouch=true, anchorCcp=ccp(0.5,1), childNum=2})
			else
				G_addSp(cell, pos, "ship_fm_reportIconBg.png", {noTouch=true, anchorCcp=ccp(0.5,1), childNum=2})
			end
		end

		-- 总强度值
		local asScore1 = asData1[2] or 0
		local asScore2 = asData2[2] or 0
		local strengthLbPosY = 20
		G_addLb(cell, ccp(hCellWidth/4, strengthLbPosY), getlocal("tactical_total_strong", {asScore1}), G_getLS(22,18), {anchorCcp=ccp(0.5, 0.5)})
		G_addLb(cell, ccp(hCellWidth/4*3, strengthLbPosY), getlocal("tactical_total_strong", {asScore2}), G_getLS(22,18), {anchorCcp=ccp(0.5, 0.5)})
	end
end

-- 间谍情报员对比
function reportBaseShow:addReportSpy(cell,cellHeight)
	if self.report and cell then
		local hCellWidth=G_VisibleSizeWidth-30
		local hCellHeight=self:getReportInfoSpyHeight()
		if cellHeight then
			hCellHeight=cellHeight
		end

		local planeTitleBg =CCSprite:createWithSpriteFrameName("report_titleBg.png")
	    planeTitleBg:setAnchorPoint(ccp(0,0))
	    local titleBgScaleX = hCellWidth/planeTitleBg:getContentSize().width
	    planeTitleBg:setScaleX(titleBgScaleX)
	    cell:addChild(planeTitleBg,1)
	    planeTitleBg:setPosition(ccp(0,hCellHeight-50))

	    local planeTitleLb=GetTTFLabel(getlocal("spy_title"),30)
		planeTitleLb:setPosition(getCenterPoint(planeTitleBg))
		planeTitleLb:setScaleX(1/titleBgScaleX)
		planeTitleBg:addChild(planeTitleLb,2)

		local lineSp=CCSprite:createWithSpriteFrameName("battle_result_line.png")
	    lineSp:setAnchorPoint(ccp(0.5,0.5))
	    lineSp:setPosition(ccp(hCellWidth/2,(hCellHeight-50)/2))
	    lineSp:setScaleX((hCellHeight-75)/lineSp:getContentSize().width)
	    lineSp:setRotation(90)
	    cell:addChild(lineSp,1)

		local asData1, asData2 = reportVoApi:getSpyInfoData(self.report,self.isAttacker)

		local myAsLb = G_addWrapLb(cell, ccp(hCellWidth/4, hCellHeight-72), getlocal("spy_reportTab1"), G_getLS(24, 20), hCellWidth/2-20, {anchorCcp=ccp(0.5, 0.5), lbType="center", fColor=G_ColorGreen, childNum=2})
		local enemyAsLb = G_addWrapLb(cell, ccp(hCellWidth/4*3, hCellHeight-72), getlocal("spy_reportTab2"), G_getLS(24, 20), hCellWidth/2-20, {anchorCcp=ccp(0.5, 0.5), lbType="center", fColor=G_ColorRed, childNum=2})

		-- 图标
		local iconWidth = 75
		local rowHeight = 135 -- vertical spacing between spy rows
		local maxCols = 4
		local shipSpPosY = hCellHeight - 100
		local mySpyList, enemySpyList = asData1[2], asData2[2]

		local function addSpyIcons(spyList, baseX)
			if not spyList then
				return
			end
			for idx, v in ipairs(spyList) do
				local row = math.floor((idx-1)/maxCols)
				local col = (idx-1)%maxCols
				local spyCfg = spyVoApi:getSpyCfg(v)
				local roleBgSp = G_addSp(cell, ccp(baseX + col*iconWidth,shipSpPosY - row*rowHeight), "spy_selectCellBg"..spyCfg.quality..".png", {noTouch=true, anchorCcp=ccp(0,1), childNum=1})
				roleBgSp:setScale(iconWidth/G_getW(roleBgSp))
				local roleSp = G_addSp(roleBgSp, ccp(G_getW(roleBgSp)/2,5), "spy_main_role"..v..".png", {noTouch=true, anchorCcp=ccp(0.5,0), childNum=1})
				roleSp:setScale(155/G_getH(roleSp))
			end
		end

		addSpyIcons(mySpyList, 0)
		addSpyIcons(enemySpyList, hCellWidth/2+5)

		-- 总强度值
		local asScore1 = asData1[1] or 0
		local asScore2 = asData2[1] or 0
		local strengthLbPosY = 20
		G_addLb(cell, ccp(hCellWidth/4, strengthLbPosY), getlocal("tactical_total_strong", {asScore1}), G_getLS(22,18), {anchorCcp=ccp(0.5, 0.5)})
		G_addLb(cell, ccp(hCellWidth/4*3, strengthLbPosY), getlocal("tactical_total_strong", {asScore2}), G_getLS(22,18), {anchorCcp=ccp(0.5, 0.5)})
	end
end

-- 战地孤岛对比
function reportBaseShow:addReportWarLand(cell,cellHeight)
	if self.report and cell then
		local hCellWidth=G_VisibleSizeWidth-30
		local hCellHeight=self:getReportInfoWarLandHeight()
		if cellHeight then
			hCellHeight=cellHeight
		end

		local planeTitleBg =CCSprite:createWithSpriteFrameName("report_titleBg.png")
	    planeTitleBg:setAnchorPoint(ccp(0,0))
	    local titleBgScaleX = hCellWidth/planeTitleBg:getContentSize().width
	    planeTitleBg:setScaleX(titleBgScaleX)
	    cell:addChild(planeTitleBg,1)
	    planeTitleBg:setPosition(ccp(0,hCellHeight-50))

	    local planeTitleLb=GetTTFLabel(getlocal("warLand_title"),30)
		planeTitleLb:setPosition(getCenterPoint(planeTitleBg))
		planeTitleLb:setScaleX(1/titleBgScaleX)
		planeTitleBg:addChild(planeTitleLb,2)

		local lineSp=CCSprite:createWithSpriteFrameName("battle_result_line.png")
	    lineSp:setAnchorPoint(ccp(0.5,0.5))
	    lineSp:setPosition(ccp(hCellWidth/2,(hCellHeight-50)/2))
	    lineSp:setScaleX((hCellHeight-75)/lineSp:getContentSize().width)
	    lineSp:setRotation(90)
	    cell:addChild(lineSp,1)

		local boomNum1, boomNum2 = reportVoApi:getWarLandData(self.report,self.isAttacker)

		local myAsLb = G_addWrapLb(cell, ccp(hCellWidth/4, hCellHeight-72), getlocal("warLand_emailTab1"), G_getLS(24, 20), hCellWidth/2-20, {anchorCcp=ccp(0.5, 0.5), lbType="center", fColor=G_ColorGreen, childNum=2})
		local enemyAsLb = G_addWrapLb(cell, ccp(hCellWidth/4*3, hCellHeight-72), getlocal("warLand_emailTab2"), G_getLS(24, 20), hCellWidth/2-20, {anchorCcp=ccp(0.5, 0.5), lbType="center", fColor=G_ColorRed, childNum=2})

		G_addSp(cell, ccp(G_getPx(myAsLb)-70, hCellHeight-170), "warLand_icon_boom.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=2})
		G_addLb(cell, ccp(G_getPx(myAsLb), hCellHeight-170), boomNum1, G_getLS(22,18), {anchorCcp=ccp(0, 0.5)})

		G_addSp(cell, ccp(G_getPx(enemyAsLb)-70, hCellHeight-170), "warLand_icon_boom.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=2})
		G_addLb(cell, ccp(G_getPx(enemyAsLb), hCellHeight-170), boomNum2, G_getLS(22,18), {anchorCcp=ccp(0, 0.5)})

		-- 伤害值
		G_addLb(cell, ccp(hCellWidth/4, hCellHeight-250), getlocal("warLand_emailDmg"), G_getLS(22,18), {anchorCcp=ccp(0.5, 0.5), fColor=G_subTitleColor})

		G_addLb(cell, ccp(hCellWidth/4*3, hCellHeight-250), getlocal("warLand_emailDmg"), G_getLS(22,18), {anchorCcp=ccp(0.5, 0.5), fColor=G_subTitleColor})

		local dmg1, dmg2 = 0, 0
		if boomNum1 > boomNum2 then
			dmg1 = (warLandVoApi:getCfg("dmgUp") * 100) .. "%"
		elseif boomNum1 < boomNum2 then
			dmg2 = (warLandVoApi:getCfg("dmgUp") * 100) .. "%"		
		end

		G_addLb(cell, ccp(hCellWidth/4, hCellHeight-280), dmg1, G_getLS(22,18), {anchorCcp=ccp(0.5, 0.5)})

		G_addLb(cell, ccp(hCellWidth/4*3, hCellHeight-280), dmg2, G_getLS(22,18), {anchorCcp=ccp(0.5, 0.5)})
	end
end

function reportBaseShow:dispose()
	self.layerNum = nil
    self.chatSender = nil
    self.totalWidth = nil
    self.titleHeight = nil

    self.btnSpace = nil--变强按钮所占高度
    self.qiangduSpace = nil
    self.iconSize = nil --所有图标的大小
    self.iconSpace = nil --所有图标的间隔
    self.detailShowFlag = nil

    self.showType = nil--showType 1 邮件战报 2 军演  3 远征军  4 异星武器掠夺  5 异星武器护航
    self.report = nil
    self.detailDialog = nil
    self.isAttacker=nil
    self.showList=nil

    self.tv = nil

    self.equipCellHeight = nil

    if self.addMonsterPlistFlag==true then
    	spriteController:removePlist("public/alienMonster/alienMonsterImage.plist")
	    spriteController:removeTexture("public/alienMonster/alienMonsterImage.png")
	    self.addMonsterPlistFlag = nil
    end

    if base.domainTechSwitch == 1 then
    	spriteController:removePlist("public/domainTech/domainTechImage.plist")
	    spriteController:removeTexture("public/domainTech/domainTechImage.pvr.ccz")
    end

    if self.addMechaPlist == true then
    	G_rp("public/mecha/fight/mechaImage_report")
    end

	if self.addYlcPlist == true then
		G_rp("public/acYlc/acYlc")
	end

	if self.addDockRefitPlist == true then
		G_rp("public/dockRefit/dockRefitImage1")
		G_rp("public/dockRefit/dockRefitImage2")
	end

	if self.addShipFormationPlist == true then
		G_rp("public/shipFormation/shipFormation_report")
	end

	if self.addSpyPlist == true then
		G_rp("public/spy/spyRoleImage")
		G_rp("public/spy/spyInfostationImage")
	end
end
