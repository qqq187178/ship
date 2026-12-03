-- 战争传记 关卡挑战上阵界面
warTaleLevelChallengeDialog = commonDialog:new()

function warTaleLevelChallengeDialog:new(layerNum, stageIdx)
    local nc = {
        layerNum = layerNum,
        stageIdx = stageIdx, --关卡
        tab = {},
        layerTab = {},
        selectedTabIndex = 0,
        tabNum = 3,
        troopType = G_FIGHT_TYPE_ZZZJ, --战斗类型
        listTb = {{},{},{},{},{},{}},
    }
    setmetatable(nc, self)
    self.__index = self
    
    return nc
end

function warTaleLevelChallengeDialog:dispose()
	self:removeEvent()

    G_rj("public/warTale/warTale_dialogBg.jpg")
    G_rj("public/warTale/warTale_topTxtBg.png")

    if self.listTb then
		for k,v in pairs(self.listTb) do
            for i = 1, 2, 1 do
                if v[i] and v[i].plist then
                    spriteController:removePlist(v[i].plist)
                    spriteController:removeTexture(v[i].png)
                end
            end

	    end
	    self.listTb = nil
	end

	self.curStageInfo = nil
	self.myBuffNode = nil
    self.limitArray = nil
    self.notUpPos = nil
    self.troopsBg = nil
    self.troopSpTb  = nil
    self.stageIdx = nil
    self.bgSize = nil
    self.troopType = nil
    self.type = nil
    self.myBuffNode = nil
    self.limitUpNum = nil

end

function warTaleLevelChallengeDialog:initTableView()
	self.panelLineBg:setVisible(false)

	local vo = warTaleVoApi:getVo()
    --当前关卡的一些信息
	self.curStageInfo = warTaleVoApi:getBattleFieldInfo(self.stageIdx)
	self.limitArray, self.notUpPos, self.limitUpNum = warTaleVoApi:getLimitInfo(self.stageIdx)

    -- 界面底图
    local contentBkg = G_addSp_noPlist(self.bgLayer, "public/warTale/warTale_dialogBg.jpg", ccp(G_SW/2, G_SH-80), {anchorCcp = ccp(0.5, 1), childNum=0})

    -- 顶上的一些信息
    self:addTopContent()

    --选择部队
    local troopsBgY = G_SH-395
    local troopsBgH = 645
    if G_is5x(1, 2) == 2 then
        troopsBgY = G_SH-365
        troopsBgH = 560
    end

    local tmpSp = CCSprite:createWithSpriteFrameName("warTale_level_posBg.png")
    local spaceY = G_is5x(27, -10)
    local troopBgHeight = G_getH(tmpSp)
    local troopBgWidth = 174
    local troopsBgSize=CCSizeMake(G_SW, troopsBgH)
    --通用的背景
    local troopsBg=G_addScale9Sp(self.bgLayer, ccp(G_SW/2, G_SH - 375), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), troopsBgSize, {anchorCcp=ccp(0.5, 1), opacity=0, childNum=2})
    self.troopsBg=troopsBg

    local firstPosY= troopsBgH
	self.troopSpTb = {} --所有部队 --两行三列
    for i=0,1,1 do
        for j=0,2,1 do
            local index=((j+1)+(i*3))
            local tankBgSp=self.troopSpTb[index]
            if self.troopSpTb[index]==nil then
            	--背景
                local bgPosX,bgPosY=troopsBgSize.width-295-i*320,firstPosY-(troopBgHeight+spaceY)*j
                tankBgSp=CCSprite:createWithSpriteFrameName("warTale_level_posBg.png")
                tankBgSp:setAnchorPoint(ccp(0,1))
                tankBgSp:setPosition(bgPosX,bgPosY)
                self.troopsBg:addChild(tankBgSp,1)
                self.troopSpTb[index]=tankBgSp

                --数字标记
                local numberSp=CCSprite:createWithSpriteFrameName("warTale_level_pos"..index..".png")
                numberSp:setAnchorPoint(ccp(1,0))
                numberSp:setPosition(ccp(tankBgSp:getContentSize().width-50,42))
                tankBgSp:addChild(numberSp,1)
            end
            self:refreshTroops(index,1) --刷新我方部队
            self:refreshTroops(index,2) --刷新对手部队
        end
    end
    self:refreshForbid()

    --挑战按钮
    local function sureHandler()  
    	--判断能量是否足够
        -- print("能量 ====》 " .. playerVoApi:getEnergy() )
        -- print("=======>  " .. cfg.energy)
    	-- if self.needShowPayPower and playerVoApi:getEnergy() < cfg.energy then
        --     smallDialog:showEnergySupplementDialog( self.layerNum + 1 )
    	-- 	return
    	-- end 

    	--判断是否满足条件
    	-- local tankTb=tankVoApi:getTanksTbByType(self.troopType)
        local tankTb = warTaleVoApi:getTankArray( self.stageIdx )
    	local tankNum = 0 --坦克上阵组
    	local tankZhongNum = 0 --坦克上阵种
    	local tankTypeNum = 0 --坦克上阵类
    	local tmpZhong = {}
    	local tmpType = {}
    	for kk, vv in pairs(tankTb) do
    		if vv and vv[1] then --这个位置有坦克
    			tankNum = tankNum + 1;
    			local tankId = vv[1]
    			local tankType = tonumber(tankCfg[tankId].type)
    			tmpZhong[tankId] = 1
				tmpType[tankType] = 1		
    		end
    	end
    	tankZhongNum = SizeOfTable(tmpZhong)   
    	tankTypeNum = SizeOfTable(tmpType)  

    	-- print("tankNum ====> " .. tostring(tankNum) )
     --    print("tankZhongNum ====> " .. tostring(tankZhongNum) )
     --    print("tankTypeNum ====> " .. tostring(tankTypeNum) )

    	if tankNum == 0 then --没选择坦克
			smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("warTale_tips_notChallenge"),28)
			return
    	end

    	for kk, vv in pairs(self.limitArray) do
			if vv.firstId == 1 then --上阵部队数必须为{1}组
				if tankNum ~= vv.value then
            		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("warTale_tips_notChallenge"),28)
					return
				end
			elseif vv.firstId == 2 then --2-N号位不可上阵
  
			elseif vv.firstId == 3 then --3-上阵坦克数必须为{1}种 坦克id
				if tankZhongNum ~= vv.value then
            		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("warTale_tips_notChallenge"),28)
					return
				end
			elseif vv.firstId == 4 then --4-上阵坦克类必须为{1}类 坦克type
				if tankTypeNum ~= vv.value then
            		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("warTale_tips_notChallenge"),28)
					return
				end
			end
    	end
        
    	--去战斗
    	warTaleVoApi:xlyBattle(self.stageIdx, tankTb, function (report)
            self:showBattle(report)
    	end )
    end
    local btnY = G_is5x(55, 28)
    local btn = G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW/2, btnY), getlocal("alliance_challenge_fight"), "newUI_btn5.png", "newUI_btn5.png", sureHandler, {anchorCcp=ccp(0.5, 0.5), childNum=10, touchNum=4})

    --如果通关了就不再显示了
    self.needShowPayPower = false --需要消耗体力？
    local passInfo = warTaleVoApi:getStageInfo( self.stageIdx )
    if passInfo and passInfo[1] and  passInfo[1] > 0 then
        self.needShowPayPower = false
    end
    if self.needShowPayPower then
        --消耗能量
        G_addLb(btn, ccp( G_getW(btn) * 0.5, G_getH(btn) + 10 ),getlocal("equip_cost_energy", {cfg.energy}),fontSize, {anchorCcp = ccp(0.5, 0), fColor = G_ColorWhite})
    end

    self:initEvent()             
end

function warTaleLevelChallengeDialog:addTopContent()
    local lbX = 25
    local titleLbX = 45
    local fontSize = G_getLS(20,18)

	--过关条件
    local needArray = warTaleVoApi:getCurrentNeedArray(self.stageIdx)
	warTaleVoApi:saveTmpStageInfo(needArray) --这个条件存起来
    local txtBg1 = G_addSp_noPlist(self.bgLayer, "public/warTale/warTale_topTxtBg.png", ccp(G_SW/2, G_SH-85), {anchorCcp = ccp(0.5, 1), childNum=1})
    local ruleTitleBg = G_addSp(txtBg1, ccp(0, G_getH(txtBg1)), "warTale_level_titleBg.png", {anchorCcp=ccp(0,1)})
	local topLbPosY = ruleTitleBg:getPositionY() - G_getH(ruleTitleBg) - 10
    local topTitleLb = G_addWrapLb(ruleTitleBg, ccp(titleLbX, G_getH(ruleTitleBg)/2),getlocal("warTale_level_passRule"),fontSize+2,G_getW(ruleTitleBg)-titleLbX-10,{lbType = "left", anchorCcp = ccp(0, 0.5), bold = true, fColor = G_ColorWhite} )

    for key, info in ipairs(needArray) do
        local value = info.value 
        if info.firstId == 2 then
            value = value * 100
        end
        local str = getlocal(("warTale_level_passRule"..info.firstId),{value})
        local passRuleLb = G_addWrapLb(txtBg1, ccp(lbX, topLbPosY),str,fontSize,G_getW(txtBg1)-lbX-10,{lbType = "left", anchorCcp = ccp(0, 1), bold = true, fColor = G_ColorWhite})
        topLbPosY = topLbPosY - G_getH(passRuleLb) - 1
    end

    -- 上阵限制
    if self.limitArray and #self.limitArray > 0 then
        local limitTitleBg = G_addSp(txtBg1, ccp(0, topLbPosY), "warTale_level_titleBg.png", {anchorCcp=ccp(0,1)})    
        local limitLbPosY = limitTitleBg:getPositionY() - G_getH(limitTitleBg) - 10
        local limitTitleLb = G_addWrapLb(limitTitleBg, ccp(titleLbX, G_getH(limitTitleBg)/2),getlocal("warTale_level_tankLimit"),fontSize+2,G_getW(limitTitleBg)-titleLbX-10,{lbType = "left", anchorCcp = ccp(0, 0.5), bold = true, fColor = G_ColorWhite} )
    
        for kk, vv in pairs(self.limitArray) do
            local str = getlocal(("warTale_tips_challengeTip" .. vv.firstId),{vv.value})
            local limitLb = G_addWrapLb(txtBg1, ccp(lbX, limitLbPosY),str, fontSize, G_getW(txtBg1)-lbX-10,{lbType = "left", anchorCcp = ccp(0, 1), bold = true, fColor = G_ColorWhite})
            limitLbPosY = limitLbPosY - G_getH(limitLb) - 1
        end
    end
    local beginY = txtBg1:getPositionY() - G_getH(txtBg1)

    --带兵量
    local troopsNumBg = G_addSp(self.bgLayer, ccp(0, beginY-20), "warTale_level_troopsNumBg.png", {anchorCcp = ccp(0, 0.5), childNum=10})
    local myNum = self.curStageInfo.myNum
    local troopsNumLb = G_addWrapLb(troopsNumBg, ccp(20, G_getH(troopsNumBg)/2), getlocal("player_leader_troop_num", {myNum}), fontSize+2, 150, {lbType = "left", anchorCcp = ccp(0, 0.5)})   

    -- bossBuff和我方buff
    local buffBtnY = G_is5x(beginY-30, beginY-72)
    -- boss
    local tankTb = {}
    for kk, vv in pairs(self.curStageInfo.tank) do
        if vv and vv ~= "" then
            local tmp = {}
                tmp[1] = tonumber(RemoveFirstChar(vv))
            table.insert(tankTb, tmp)
        end
    end
    local function bossBuffCallback(object, fn, tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local content = {}
		content.tankBuff = tankTb
		content.att = self.curStageInfo.att --敌方buff

        warTaleVoApi:showBuffSD(self.layerNum + 1, content, getlocal("warTale_level_enemyAureole"))
    end
    G_addBtn(self.bgLayer, self.layerNum, ccp(G_is5x(G_SW-27, 30), buffBtnY), "", "warTale_level_bossBuff.png", "warTale_level_bossBuff.png", bossBuffCallback, {anchorCcp=ccp(0.5, 0.5), childNum=10, touchNum=3, scale=0.5})

    --自己的buff
    local function myTanksBuffCallback(object, fn, tag)
        local tankTb = warTaleVoApi:getTankArray(self.stageIdx)
        local content = {}
		content.tankBuff = tankTb

        warTaleVoApi:showBuffSD(self.layerNum + 1, content, getlocal("warTale_level_myAureole"))
    end
    local myBuffBtn = G_addBtn(self.bgLayer, self.layerNum, ccp(G_is5x(G_SW-83, 82), buffBtnY), "", "warTale_level_selfBuff.png", "warTale_level_selfBuff.png", myTanksBuffCallback, {anchorCcp=ccp(0.5, 0.5), childNum=10, touchNum=3, scale=0.5})
end

function warTaleLevelChallengeDialog:initEvent()
	--这个是关闭的事件
    local function listener(event, data)
        self:close()
    end
    self.listener = listener
    if(eventDispatcher:hasEventHandler("warTale.XlyChallengeClose", listener) == false) then
        eventDispatcher:addEventListener("warTale.XlyChallengeClose", listener)
    end	
end

function warTaleLevelChallengeDialog:removeEvent()
    if(eventDispatcher:hasEventHandler("warTale.XlyChallengeClose", self.listener) == true)then
        eventDispatcher:removeEventListener("warTale.XlyChallengeClose", self.listener)
    end
    self.listener = nil
end

function warTaleLevelChallengeDialog:showBattle( report )

	--自己把Boss名字加上
	report.p[1][1]= getlocal("RankScene_star") .. self.stageIdx --敌方名字
	report.p[1][2]=1 --等级
	local isAttacker=true
	if report.p[1][3] == 1 then
		isAttacker = false
	end
	local data={data={report=report},
					battleType = self.troopType, 
					isAttacker=isAttacker,isReport=false}

	battleScene:initData(data, nil, nil, self.layerNum + 1)
end

--刷新部队
function warTaleLevelChallengeDialog:refreshTroops(index,troopsType)
    if self.troopSpTb[index]==nil or self.troopsBg==nil then
    	return
    end
    local stageInfo = self.curStageInfo

    local tankBgSp = self.troopSpTb[index]
    local iconWidth=70
    local troopBgWidth,troopBgHeight=tankBgSp:getContentSize().width,tankBgSp:getContentSize().height
    local troopInfo,tankPosX,tankPosY
    local troopsBgPic
    if troopsType == 1 then --我方部队
        troopsBgPic = "warTale_level_selfBg.png"
	   	tankPosX,tankPosY=83, G_is5x(30, 45)

		-- local myTanks=tankVoApi:getTanksTbByType(self.troopType)
        local myTanks = warTaleVoApi:getTankArray(self.stageIdx)
		troopInfo=myTanks[index]

    else --敌人
        troopsBgPic = "warTale_level_bossBg.png"
    	tankPosX,tankPosY=196, G_is5x(133, 148)
    	if stageInfo.tank[index] == "" or not stageInfo.tank[index] then --这个位置没有
    		--加一个背景框
            -- G_addSp( tankBgSp, ccp(tankPosX, tankPosY), "Icon_BG.png", { scaleX = 0.9, scaleY = 0.9, anchorCcp = ccp(0.5, 0.5), childNum = 1})
    	else
	    	troopInfo = {}
	    	troopInfo[1] = tonumber(RemoveFirstChar(stageInfo.tank[index]))  --坦克id
	    	troopInfo[2] = stageInfo.enemyNum[index] --坦克数量
    	end
    end

    local tankTag=troopsType*100+index
    local addBtnTag=troopsType*10+index
    local tankSp=tolua.cast(tankBgSp:getChildByTag(tankTag),"LuaCCSprite")
    local addBtnSp=tolua.cast(tankBgSp:getChildByTag(addBtnTag),"LuaCCSprite")
	if troopInfo==nil or troopInfo[1]==nil then
        if troopsType==1 then
        	if index == self.notUpPos then --显示锁头
        		if addBtnSp == nil then
        			G_addSp(tankBgSp, ccp(tankPosX,tankPosY), "warTale_level_lockBg.png", {anchorCcp = ccp(0.5, 0.5), tag = addBtnTag  } )
        		end
        	else
	            --没有tank的时候显示标记
	            if addBtnSp==nil then
	                local function showSelectTankDialog()  
                        if G_checkClickEnable() == false then
                            do return end
                        else
                            base.setWaitTime = G_getCurDeviceMillTime()
                        end
                                       	
	                    local function refreshMyTroops(id,num)
                            warTaleVoApi:setTanksByType(self.stageIdx, index, id, num) --设置坦克
	                        -- tankVoApi:setTanksByType(self.troopType, index, id, num) 
	                        self:refreshTroops(index,1) --刷新我方部队
                            self:refreshForbid()
	                    end
	                    warTaleVoApi:showXlySelectTankSmallDialog(self.layerNum+1,refreshMyTroops,index, self.stageIdx)
	                end
	                addBtnSp=LuaCCSprite:createWithSpriteFrameName("warTale_level_selfBg.png",showSelectTankDialog)
	                addBtnSp:setTouchPriority(-(self.layerNum-1)*20-4)
	                addBtnSp:setPosition(tankPosX,tankPosY)
	                addBtnSp:setTag(addBtnTag)
                    addBtnSp:setOpacity(0)
	                tankBgSp:addChild(addBtnSp,1)
	                -- 忽隐忽现
	                local fade1=CCFadeTo:create(1,55)
	                local fade2=CCFadeTo:create(1,255)
	                local seq=CCSequence:createWithTwoActions(fade1,fade2)
	                local repeatEver=CCRepeatForever:create(seq)
	                addBtnSp:runAction(repeatEver)
	            else
	                addBtnSp:setPosition(tankPosX,tankPosY)
	                addBtnSp:setVisible(true)
	            end
	            if tankSp then
	                tankSp:setVisible(false)
	                tankSp:setPosition(-99999,tankPosY)
	            end
        	end
        end
	else

        if addBtnSp then
            addBtnSp:setPosition(-99999,tankPosY)
            addBtnSp:setVisible(false)
        end
        local tankId= troopInfo[1]
        local tankNum = troopInfo[2]
        if tankSp then
            tankSp:removeFromParentAndCleanup(true)
            tankSp=nil
        end


        local function deleteTankHandler()
            warTaleVoApi:deleteTanksTbByType(self.stageIdx, index)
            -- tankVoApi:deleteTanksTbByType(self.troopType,index)
            self:refreshTroops(index,1) --刷新我方部队
            self:refreshForbid()
        end
        local function showTankInfo() --显示坦克信息去
            require "luascript/script/componet/tankInfoDialog"
            tankInfoDialog:create(nil, tonumber(tankId), self.layerNum + 1)
        end
        local handler
        if troopsType==1 then
            handler=deleteTankHandler
        else
            handler=showTankInfo
        end
        
        -- 背景
        tankSp = G_addSp(tankBgSp, ccp(tankPosX,tankPosY), troopsBgPic, {anchorCcp=ccp(0.5, 0.5), childNum=1,touchNum=4,layerNum=self.layerNum,callFun=handler})
        tankSp:setTag(tankTag)

        -- 船图标
        local touchSp, showType, resInfo
        if troopsType == 1 then
            showType = 1
        else
            showType = 2
        end
        local tankFrameName,showSkinFlag=boatSkinVoApi:getFleetPicWithSkin(showType, "a"..tankId, nil, true)
        if showSkinFlag==true then
            resInfo = boatSkinVoApi:loadInfoSkinPlist("a"..tankId)
        else
            local fleetId = tonumber(tankId)
            local fid = GetTankOrderByTankId(fleetId)
            local plist = "boatImage/pressedPkg/newBoat/boat"..fid.."Image.plist"
            local png = "boatImage/pressedPkg/newBoat/boat"..fid.."Image.png"
            spriteController:addPlist(plist)
            spriteController:addTexture(png)
            resInfo = {plist=plist,png=png}
        end
        self.listTb[index][troopsType] = resInfo

        local touchSp = G_addSp(tankSp, getCenterPoint(tankSp), tankFrameName, {anchorCcp=ccp(0.5, 0.5), childNum=3})
        if tankId == 10033 then
            touchSp:setScale(310/G_getW(touchSp))
        else
            touchSp:setScale(150/G_getW(touchSp))
        end
        touchSp:setFlipX(true)
        --数量
        local numBg = G_addSp(tankSp, ccp(110,12), "warTale_level_posNumBg.png", {anchorCcp=ccp(0, 0), childNum=4})
        G_addLb(numBg, ccp(2, G_getH(numBg)/2),tostring(tankNum),G_getLS(20,18), {anchorCcp = ccp(0, 0.5), fColor = G_ColorWhite, childNum=1})
	end
end

--刷新不可上阵坦克
function warTaleLevelChallengeDialog:refreshForbid()
--这个方法计算坦克上阵组数，达到限制条件不再弹出选择坦克面板
    if self.limitUpNum then
        local tankTb = warTaleVoApi:getTankArray(self.stageIdx)
        local tankNum = 0 --坦克上阵组
        for kk, vv in pairs(tankTb) do
            if vv and vv[1] then --这个位置有坦克
                tankNum = tankNum + 1;     
            end
        end
        local iconWidth = 70
        local tankPosX = 15+iconWidth/2

        local troopsType = 1 
        for i=0,1,1 do
            for j=0,2,1 do
                local index=((j+1)+(i*3))
                if index ~= self.notUpPos then
                    local tankBgSp=self.troopSpTb[index]
                    local tankTag=troopsType*100+index
                    local addBtnTag=troopsType*10+index
                    local tankSp=tolua.cast(tankBgSp:getChildByTag(tankTag),"LuaCCSprite")
                    local addBtnSp=tolua.cast(tankBgSp:getChildByTag(addBtnTag),"LuaCCSprite")

                    if tankSp and tankSp:isVisible() then --这个位置上阵坦克了

                    else
                        if tankNum == self.limitUpNum then --加号不许显示了
                            if addBtnSp then
                                addBtnSp:setPositionX(-99999)
                            end
                        elseif tankNum < self.limitUpNum then --加号恢复回来
                            if addBtnSp then
                                addBtnSp:setPositionX(tankPosX)
                            end
                        end                    
                    end
                end
            end
        end
    end
end

function warTaleLevelChallengeDialog:tick()
end