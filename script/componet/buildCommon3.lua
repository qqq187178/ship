
buildCommon3={

}

function buildCommon3:new(mx,my,closeFun)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.buffData1=nil
    nc.bListLbTb={}
    mx=mx or 0
    my=my or 0
    nc.closeFun=closeFun
    nc.buildPos=ccp(300+mx, G_SH-380+my)
    nc.buildEnable=true
    nc.buildState=1
    G_ap("boatImage/newUI2/newUI_build")
    return nc
end

--container:父容器 bgLayer:背景层 bid:建筑ID  dialog:对话框
function buildCommon3:init(layerNum,bid,isShowPoint,taskFinishNeedLv)
    local type1Task = {"jq20","jq37","jq21","jq25","jq22","jq23","jq24","jq27","jq32"} --XX建筑升级的任务类型
    local state,taskCfg,step = chapterTaskVoApi:getGuideState()
    for k, v in pairs(type1Task) do
        if taskCfg and taskCfg.type == v then
            self.isType1Task = true
        end
    end
    if state and state ~= "false" and chapterTaskVoApi:getCurIdx() == "towerMissionDialog" then
        chapterTaskVoApi:stopCurStep()
    end
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.bid=bid
    self.bType=buildingVoApi:getBuildTypeById(bid)
    self.isShowPoint=isShowPoint
    self.taskFinishNeedLv=taskFinishNeedLv
    self.isFreeBtn=false

    -- 引导下一步
    if bid==116 and (otherGuideMgr.isGuiding and otherGuideMgr.curStep and otherGuideMgr.curStep==127)then
        otherGuideMgr:toNextStep(128)
    end

    print("build.....", bid, self.bType)

    if self.bType==4 or self.bType==6 or self.bType==14 then
        G_ap("boatImage/newUI2/newUI_tankFactoryEff", 1, true)
        G_addOneEff(self.bgLayer, ccp(G_SW*0.5, G_SH-364-80), 15, "newUI_boat_eff1_wave", {delay = 0.08, scale = 2, childNum=1})
    elseif self.bType == 21 then
        G_ap("public/relic/relicImage2")
        G_addSp_noPlist(self.bgLayer, "public/relic/relic_bkg_5.jpg", ccp(0,G_SH-80), {anchorCcp=ccp(0,1), childNum=1})
    else
	   G_addSp_noPlist(self.bgLayer, "boatImage/newUI2/new_build_bkg.jpg", ccp(0,G_SH-80), {anchorCcp=ccp(0,1), childNum=1})
    end

    local bvo=buildingVoApi:getBuildiingVoByBId(self.bid)
    local cellH=G_SH-80
    local bcfg=buildingCfg[self.bType]

    if self.bType == 7 then
        self.buildSp=baseSkinVoApi:getCurSkin(self.bgLayer, ccp(self.buildPos.x+30, self.buildPos.y+50), true, 350)
        if baseSkinVoApi:getUseSkinId() == 71 then
            self.buildSp:setScale(1.1)
            self.buildSp:setPosition(ccp(self.buildPos.x+30, self.buildPos.y+10))
        elseif baseSkinVoApi:getUseSkinId() == 75 then
            self.buildSp:setScale(1.3)
        elseif baseSkinVoApi:getUseSkinId() == 79 then
            self.buildSp:setScale(1.3)
            self.buildSp:setPosition(ccp(self.buildPos.x-30, self.buildPos.y-30))
        elseif baseSkinVoApi:getUseSkinId() == 91 then
            self.buildSp:setScale(1.2)
            self.buildSp:setPosition(ccp(self.buildPos.x-20, self.buildPos.y-10))
        elseif baseSkinVoApi:getUseSkinId() == 92 then
            self.buildSp:setScale(1.1)
            self.buildSp:setPosition(ccp(self.buildPos.x+10, self.buildPos.y+15))
        elseif baseSkinVoApi:getUseSkinId() == 93 then
            self.buildSp:setScale(1.2)
            self.buildSp:setPosition(ccp(self.buildPos.x+30, self.buildPos.y+30))
        elseif baseSkinVoApi:getUseSkinId() == 94 then
            self.buildSp:setScale(1.2)
            self.buildSp:setPosition(ccp(self.buildPos.x-10, self.buildPos.y+10))
        elseif baseSkinVoApi:getUseSkinId() == 102 then
            self.buildSp:setScale(1)
            self.buildSp:setPosition(ccp(self.buildPos.x+20, self.buildPos.y+30))
        end
    else
        local iconPic = buildingVoApi:getBuildPic(self.bType)
        local posTb=self.buildPos
        if self.bType>=1 and self.bType<=4 then
            posTb.x=posTb.x+50
            posTb.y=posTb.y+30
        elseif self.bType == 21 then
            posTb.x=posTb.x+10
            posTb.y=posTb.y+70
        end
        local buildSp=G_addSp(self.bgLayer, posTb, iconPic, {anchorCcp=ccp(0.5,0.5), childNum=2, scale=1.3})

        -- if self.bType==4 or self.bType==6 or self.bType==14 then
        if false then -- 海上建筑：造船厂、改船厂、油井。在建造界面不用漂浮状态效果
            local up=CCMoveBy:create(1,CCPointMake(0,2))
            local down=CCMoveBy:create(1,CCPointMake(0,-2))
            local seq=CCSequence:createWithTwoActions(up,down)
            buildSp:runAction(CCRepeatForever:create(seq))
        end
        self.buildSp=buildSp
    end

    local titleBgPic = "new_build_bkg6.png"
    if self.bType == 21 then
        titleBgPic = "relic_month_nameBg2.png"
    end
    local titleBkg=G_addSp(self.bgLayer, ccp(G_SW*0.5,cellH-100), titleBgPic, {anchorCcp=ccp(0.5,0.5), childNum=1})
    self.buildLvLb=G_addLb(titleBkg, ccp(G_getW(titleBkg)*0.5, G_getH(titleBkg)*0.5), G_LV()..bvo.level, 22, {anchorCcp=ccp(0.5,0.5), childNum=3})

    if self.bType == 21 then
        titleBkg:setPositionY(cellH-50)
        self.buildSp:setVisible(false)
    end

    --infoBtn
    local function infoFun()
        require "luascript/script/componet/cmdLvInfoSmallDialog"
        local td = cmdLvInfoSmallDialog:new()
        local params = {width = 560, height = 750, layerNum = self.layerNum+1, closeCallBack = callBack, parent = self, isUseAmi = isUseAmi, closeUseAmi = closeUseAmi, titleStr = getlocal("building_Lv_unlock"), needRefresh = needRefresh}
        td:init(params)
    end
    if bid == 1 then
        local bbtn=G_addBtn(titleBkg, self.layerNum, ccp(G_getW(titleBkg)+70,G_getH(titleBkg)*0.5), nil, "new_info_btn.png", "new_info_btn_down.png", infoFun, {childNum=9})
        if G_is5x(1, 0)==0 then
            bbtn:setPositionY(G_getPy(bbtn)+80)
        end
    end

    self:initOtherBtn(self.bgLayer, cellH)


    if G_is5x(1, 0)==0 and bid~=3 then
        self.buildSp:setScale(0.8)
        self.buildSp:setPositionY(G_getPy(self.buildSp)+60)
    end

    if self:isMaxLv()==true then
        self:showMaxLv()
        return self.bgLayer
    end

    -- init progress
    self.progressBkg=CCNode:create()
    self.bgLayer:addChild(self.progressBkg, 20)
    local progressPosX = G_SW*0.5
    local btnLbY=105
    AddProgramTimer(self.progressBkg,ccp(progressPosX,btnLbY+5),11,22,"","newUI_proBkg.png","newUI_pro.png",33)
    local progress = tolua.cast(self.progressBkg:getChildByTag(11),"CCProgressTimer")
    progress:setPercentage(1)

    G_addSp(self.progressBkg, ccp(progressPosX-20, btnLbY+26), "newUI_timeIcon.png", {anchorCcp=ccp(1,0.5), childNum=2, scale=0.8})    
    G_addLb(self.progressBkg, ccp(progressPosX-20, btnLbY+26), "", 20, {anchorCcp=ccp(0,0.5), tag=666})

    local bkg4PosY, bkg4Height, resPanelBkgPosY, resPanelBkgHeight = 443, 280, 396, 235
    if bid == 127 then
        bkg4PosY = bkg4PosY + 65
        bkg4Height = bkg4Height + 65
        resPanelBkgPosY = resPanelBkgPosY + 65
        resPanelBkgHeight = resPanelBkgHeight + 65
    end

    G_addScale9Sp(self.bgLayer, ccp(G_SW*0.5, bkg4PosY), "new_build_bkg4.png", CCRect(320, 42, 1, 1), CCSizeMake(G_SW, bkg4Height), {anchorCcp=ccp(0.5,1), childNum=1})

    local function callFun()
        self:refreshBtn()
    end
    self.resPanelBkg=G_addScale9Sp(self.bgLayer, ccp(5,resPanelBkgPosY), "newUI_bkg3.png", CCRect(14,14,1,1), CCSizeMake(G_SW-10,resPanelBkgHeight), {anchorCcp=ccp(0,1), chilNum=2, opacity=0} )
    require "luascript/script/componet/upgradeRequire2"
    self.resPanel=upgradeRequire2:new()
    self.resPanel:create_build(self.resPanelBkg, bvo, self.layerNum+1, callFun)

    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(tvCallBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW, G_SH-80),nil)--4是上下间隔
    self.tv:setPosition(ccp(0,0))
    self.bgLayer:addChild(self.tv,2)

    local sy=500
    local bkgH=135
    local bkg=G_addScale9Sp(self.bgLayer, ccp(9999, sy), "new_build_bkg2.png", CCRect(200, 29, 1, 1), CCSizeMake(G_SW, 120), {anchorCcp=ccp(0,0.5)} )   
    self.listBkg=bkg
    local titleLb=G_addLb(bkg, ccp(G_getW(bkg)*0.5, G_getH(bkg)-15), getlocal("newUI_speed_lb27"), G_getLS(20,18), {anchorCcp=ccp(0.5,0.5), childNum=2})
    self.leftArrowSp=G_addSp(bkg, ccp(30, 120*0.5), "newUI_arrow_left.png", {anchorCcp=ccp(0.5,0.5), childNum=3})
    self.rightArrowSp=G_addSp(bkg, ccp(G_SW-30, 120*0.5), "newUI_arrow_right.png", {anchorCcp=ccp(0.5,0.5), childNum=3})

    self.buildingTb=buildingVoApi:getBuildingList()
    local function tvCallBack(...)
        return self:buildListEventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(tvCallBack)
    self.listTv=LuaCCTableView:createHorizontalWithEventHandler(hd,CCSizeMake(G_SW-80, 120),nil)--4是上下间隔
    self.listTv:setTableViewTouchPriority(-(layerNum-1)*20-3)
    self.listTv:setPosition(ccp(40,0))
    bkg:addChild(self.listTv,2)

    self:checkHcgcGuid()

    return self.bgLayer
end

function buildCommon3:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return 1
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(G_SW, G_SH-80)
    elseif fn=="tableCellAtIndex" then

        local cell=CCTableViewCell:new()
        cell:autorelease()
        
        self:initInfo(cell)
	    self:initRes(cell)

        return cell
    elseif fn=="ccTouchBegan" then
        isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        isMoved=true
    elseif fn=="ccTouchEnded"  then

    end
end

function buildCommon3:initInfo(bkg, isCur)
    
    local bvo=buildingVoApi:getBuildiingVoByBId(self.bid)
    local strTb=isCur and self:getCurDesc(bvo) or self:getDesc(bvo)
    if strTb then
        local bkgH=124
        if #strTb==3 then
            bkgH=150
        elseif #strTb==4 then
            bkgH=180
        end

        local infoBkg=G_addScale9Sp(bkg, ccp(0, 580), "new_build_bkg5.png", CCRect(1, 1, 1, 1), CCSizeMake(260, bkgH), {anchorCcp=ccp(0,0), opacity=0} )
        G_addSp(infoBkg, ccp(0, 0), "new_build_bkg5.png", {anchorCcp=ccp(0,0), scaleY=bkgH/124} )
        G_addLb(infoBkg, ccp(10, bkgH-25), getlocal(isCur and "newUI_speed_lb30" or "newUI_speed_lb24"), G_getLS(20,18), {anchorCcp=ccp(0,0.5), childNum=3})

        local lbW=320
        for k,v in pairs(strTb) do
            local lb1=G_addLb(infoBkg, ccp(10, bkgH-30-30*k), v[1], G_getLS(20,16), {anchorCcp=ccp(0,0.5), childNum=3})
            if v[2] then
                G_addLb(infoBkg, ccp(10+G_getW(lb1), bkgH-30-30*k), v[2], G_getLS(20,16), {anchorCcp=ccp(0,0.5), childNum=3, fColor=G_ColorEquipGreen})
            end
        end
    end
end

function buildCommon3:getDesc(bvo)
    local bType=buildingVoApi:getBuildTypeById(bvo.id)
    local bcfg=buildingCfg[bType]
    local descStr=bcfg.buildDescription
    local strTb={}

    if bvo.level<1 then
        return nil
    end

    local tmpLv=(bvo.level<1 and 1 or bvo.level)
    if bType==7 then
        local num1=Split(bcfg.produceSpeed,",")[tmpLv]
        local num11=Split(bcfg.produceSpeed,",")[tmpLv+1]
        local num2=Split(bcfg.capacity,",")[tmpLv]
        local num22=Split(bcfg.capacity,",")[tmpLv+1]
        local str1=getlocal("sample_build_des_07_d98", {FormatNumber(num11-num1)})
        local str2=getlocal("sample_build_des_07_d98", {FormatNumber(num22-num2)})
        strTb[1]={getlocal(descStr.."_d1", {FormatNumber(num1)}), str1}
        strTb[2]={getlocal(descStr.."_d2", {FormatNumber(num2)}), str2}

        local unlockTb=homeCfg.pIndexArrayByLevel[tmpLv+1]
        if tmpLv>1 and unlockTb and #unlockTb>0 then
            local areaNum=0
            for k,v in pairs(unlockTb) do
                local buildName=""
                local buildType=homeCfg.buildingUnlock[v].type
                if type(buildType)==type(table) then
                    buildType=buildType[1]
                end
                if buildType>=1 and buildType<=4 then
                    areaNum=areaNum+1
                else
                    buildName=getlocal(buildingCfg[buildType].buildName)
                    table.insert(strTb, {getlocal("sample_build_des_07_d3"), buildName})
                end
            end
            if areaNum>0 then
                buildName=getlocal("sample_build_des_07_d99", {areaNum})
                table.insert(strTb, {getlocal("sample_build_des_07_d3"),buildName})
            end
        end
    elseif bType<=5 then
        local num1=Split(bcfg.capacity,",")[tmpLv]
        local num11=Split(bcfg.capacity,",")[tmpLv+1]
        local num2=Split(bcfg.produceSpeed,",")[tmpLv]
        local num22=Split(bcfg.produceSpeed,",")[tmpLv+1]
        local str1=getlocal("sample_build_des_07_d98", {FormatNumber(num11-num1)})
        local str2=getlocal("sample_build_des_07_d98", {FormatNumber(num22-num2)})
        strTb[1]={getlocal(descStr.."_d1", {FormatNumber(num2)}), str2}
        strTb[2]={getlocal(descStr.."_d2", {FormatNumber(num1)}), str1}
    elseif bType==6 or bType==8 or bType==14 then
        strTb[1]={getlocal(descStr.."_d1", {5*tmpLv}), getlocal(descStr.."_d2")}
    elseif bType==10 then
        local num1=Split(bcfg.capacity,",")[tmpLv] or 0
        local num2=Split(bcfg.capacity,",")[tmpLv+1]-num1
        local str=getlocal("sample_build_des_07_d98", {FormatNumber(num2)})
        strTb[1]={getlocal(descStr.."_d1", {FormatNumber(num1)}), str}
    elseif bType==20 then
        if tmpLv > 0 then
            -- 内政效果
            local nzCurBuff = warAirShipVoApi:getBuildBuff(1, tmpLv)
            local nzNextBuff = warAirShipVoApi:getBuildBuff(1, tmpLv+1)
            local addValue1 = tonumber(string.format("%.4f", (nzNextBuff - nzCurBuff))) * 100
            -- 抽奖资源消耗
            local xhCurBuff = warAirShipVoApi:getBuildBuff(2, tmpLv)
            local xhNextBuff = warAirShipVoApi:getBuildBuff(2, tmpLv+1)
            local addValue2 = tonumber(string.format("%.4f", (xhNextBuff - xhCurBuff))) * 100
            strTb[1]={getlocal("airship_build_buff1", {tonumber(nzCurBuff)*100}), getlocal("armorMatrix_suit_add_attr", {addValue1})}
            strTb[2]={getlocal("airship_build_buff2", {tonumber(xhCurBuff)*100}), getlocal("armorMatrix_suit_add_attr", {addValue2})}
        end
    else
        strTb=nil
    end

    return strTb

    -- if bType<=5 then
    --     descStr1=getlocal(descStr.."_d1", {FormatNumber(Split(bcfg.capacity,",")[tmpLv])})
    --     descStr2=getlocal(descStr.."_d2", {FormatNumber(Split(bcfg.produceSpeed,",")[tmpLv])})
    -- elseif bType==6 or bType==8 then
    --     descStr1=getlocal(descStr.."_d1")
    --     descStr2=getlocal(descStr.."_d2")
    -- elseif bType==10 then
    --     descStr1=getlocal(descStr, {FormatNumber(Split(bcfg.capacity,",")[tmpLv])})
    -- else
    -- end

    -- return descStr1, descStr2
end

function buildCommon3:isMaxLv()
    local bvo=buildingVoApi:getBuildiingVoByBId(self.bid)
    local maxLv = tonumber(playerVoApi:getMaxLvByKey("buildingMaxLevel"))
    if self.bid==6 then
        maxLv=1
    elseif self.bid==106 then
        maxLv=buildingVoApi:canUpgradeMaxLevel(18)
    elseif bvo.id==116 then
        maxLv=buildingCfg[bvo.type].maxLevel
    elseif bvo.id==127 then
        maxLv=buildingCfg[bvo.type].maxLevel
    end
    if bvo.level>=maxLv then --已经达到最大等级
        return true
    end
    return false
end


function buildCommon3:buildListEventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return #self.buildingTb
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(120, 120)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local bvo=self.buildingTb[idx+1]
        local bType=buildingVoApi:getBuildTypeById(bvo.id)
        local bcfg=buildingCfg[bType]

		if bType == 7 then
            -- baseSkinVoApi:getCurSkin(cell, ccp(60,60), nil, 100)
            --修改为默认基地皮肤
            local baseSp=G_addSp(cell, ccp(60,60), "zhu_ji_di_building.png", {anchorCcp=ccp(0.5,0.5)})
            baseSp:setScale(100/G_getW(baseSp))
        else
            local iconPic = bcfg.style
            local bsp=G_addSp(cell, ccp(60,60), iconPic, {anchorCcp=ccp(0.5,0.5), childNum=1})
            bsp:setScale(100/G_getW(bsp))
		end
		
        local function quickFun(a,b,tag)
            local function callFun(isSpeed, isSeek)
                self:updateUI()
            end
            buildingClkApi:superHandler(self.buildingTb[tag], self.layerNum, callFun, self)
        end
		G_addSp(cell, ccp(66,66), "newUI_arrow.png", {anchorCcp=ccp(0,1), childNum=2, layerNum=self.layerNum+1, touchNum=2, callFun=quickFun, tag=idx+1})
        G_addSp(cell, ccp(0,0), "blueBg.png", {anchorCcp=ccp(0,0), scale=1.2, childNum=2, layerNum=self.layerNum+1, touchNum=2, callFun=quickFun, tag=idx+1, opacity=0})

		local leftTime=buildingVoApi:getUpgradeLeftTime(bvo.id)
    	local timeLb=G_addLb(cell, ccp(60,6), GetTimeStr(leftTime), 18, {anchorCcp=ccp(0.5,0), childNum=2})
    	self.bListLbTb[idx+1]={timeLb, bvo.id}
    	
        return cell
    elseif fn=="ccTouchBegan" then
        isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        isMoved=true
    elseif fn=="ccTouchEnded"  then
    elseif fn=="ccScrollEnable" then
        if #self.buildingTb<5 then
             return 0
        else
             return 1
        end
    end
end

function buildCommon3:getQuickGem()
    local costResGem=self.resPanel:getCostNum(true, self.bType)
    local buffData1 = G_findBuffData("b1")
    local bvo=buildingVoApi:getBuildiingVoByBId(self.bid)
    local time=buildingVoApi:getBuildingTime(self.bType, bvo.level, buffData1 and buffData1.rate)
    local costTimeGem=TimeToGems(time-playerVoApi:getFreeTime())

    return costResGem+costTimeGem
end

function buildCommon3:initRes(cell)
    
	local bvo=buildingVoApi:getBuildiingVoByBId(self.bid)
    self.buildState=bvo.status
    local bsloVo=buildingSlotVoApi:getSlotByBid(self.bid)
    local sy= self.bid == 127 and 490 or 420
    G_addSp(cell, ccp(G_SW*0.5, sy), "new_build_bkg4.png", {anchorCcp=ccp(0.5,0.5), childNum=1})
    G_addLb(cell, ccp(G_SW*0.5, sy+2), getlocal("newUI_tankFactory_lb1"), 22, {anchorCcp=ccp(0.5,0.5), childNum=2})

    -- res
    sy=sy-23
    local bkg2=G_addScale9Sp(cell, ccp(0, -36), "new_build_bkg1.png", CCRect(110, 91, 1, 1), CCSizeMake(G_SW, 196), {anchorCcp=ccp(0,0)} )

    -- if buildingVoApi:isMax(bvo)==true then
    -- 	do return end
    -- end

    -- btn
    local function callFun(isSpeed, isSeek)
    	if isSpeed==true and self.speedUpSmallDialog ~= nil then
            self.speedUpSmallDialog:close()
            self.speedUpSmallDialog = nil
        elseif isSeek==true then
            self:refreshBtn() --军团帮助后刷下按钮
        end
        -- 引导下一步
        if self.bid==116 and (otherGuideMgr.isGuiding and otherGuideMgr.curStep and otherGuideMgr.curStep==128)then
            otherGuideMgr:toNextStep(129)
        end
    	self:updateUI()
        self:checkHcgcGuid()
    end

    local function quickLvFun()
        local costNum=self:getQuickGem()
        local function callFun()
            local function serverUpgrade(fn,data)
                if base:checkServerData(data)==true then
                    local bvo=buildingVoApi:getBuildiingVoByBId(self.bid)
                    buildingVoApi:superUpgradeBuild(bvo.id)
                    buildingVoApi:refreshChapterTask(bvo.id)

                    if self and self.buildLvLb and G_isNull(self.buildLvLb) == false then
                        self.buildLvLb:setString(G_LV()..bvo.level)
                        
                        if self:isMaxLv()==false then
                            self:refreshBtn()
                            self:updateUI()
                            self.resPanel:setBuildVo(bvo)
                        end
                        buildingVoApi:addBuildLevelUpEff(self.buildSp, self.bid)
                    end

                    if self.bid==1 or self.bid=="1" then
                        local vo=buildingVoApi:getMaxLevelingVoByBtype(7) --指挥中心
                        G_sendGerEvent("e1005", vo.level)
                    elseif self.bid==3 or self.bid=="3" then
                        local vo=buildingVoApi:getMaxLevelingVoByBtype(8) --科研中心
                        G_sendGerEvent("e1002", vo.level)
                    elseif bvo.type==1 or bvo.type=="1" then
                        local vo=buildingVoApi:getMaxLevelingVoByBtype(1)
                        G_sendGerEvent("e1009", vo.level)
                    elseif bvo.type==4 or bvo.type=="4" then
                        local vo=buildingVoApi:getMaxLevelingVoByBtype(4)
                        G_sendGerEvent("e1008", vo.level)
                    end

                    if newGuidMgr and newGuidMgr:isNewGuiding() and newGuidMgr.gotoLevelUpBuild then
                        local blv=buildingVoApi:getBuildingVoByBtype(7)[1].level
                        if blv==3 then
                            newGuidMgr:moveQuan()
                        end
                    else
                        self:checkHcgcGuid()
                    end
                end
            end

            if costNum>playerVoApi:getGems() then
                local function buyGems()
                    vipVoApi:showRechargeDialog(self.layerNum+1)
                end
                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nilFunc,getlocal("dialog_title_prompt"),getlocal("ac_xrqd_lab24", {costNum}),nil,self.layerNum+1,nil,nil,buyGems,getlocal("confirm"),getlocal("activity_heartOfIron_goto"))
            else
                socketHelper:building_gemsdo(bvo.id,bvo.type,serverUpgrade)
            end
        end

        if costNum==0 then
            callFun()
        else
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),callFun,getlocal("dialog_title_prompt"),getlocal("newUI_speed_lb31", {costNum}),nil,self.layerNum+1,nil,nil,nil,getlocal("confirm"),getlocal("cancel"))
        end
    end

    local function lvFun()
        if newGuidMgr and newGuidMgr:isNewGuiding() and newGuidMgr.gotoLevelUpBuild then
            local blv=buildingVoApi:getBuildingVoByBtype(7)[1].level
            if blv==3 then
                newGuidMgr:gotoLevelUpBuild()
            end
        end
        if bvo and bvo.level == 4 and self.bid == 1 then
            self.guide4 = true
        end
    	buildingClkApi:lvFun(bvo, self.layerNum, callFun)
        if hcgcGuide then
            hcgcGuide:removeEff()
        end
    end

    local function cancleHandler()
    	buildingClkApi:cancleHandler(bvo, self.layerNum, callFun)
    end

    local function superHandler()
    	buildingClkApi:superHandler(bvo, self.layerNum, callFun, self)
    	
    end

    local function freeAccHandler()
        local function callBack()
            callFun()
            buildingVoApi:addBuildLevelUpEff(self.buildSp, self.bid)
        end
    	buildingClkApi:freeAccHandler(bvo, callBack)
    end

    local function seekHelpHandler()
    	buildingClkApi:seekHelpHandler(bvo, self.layerNum, callFun)
    end

    local totalTime=buildingVoApi:getUpgradingTotalUpgradeTime(self.bid)
    if bvo.status==2 and totalTime then
        local state,taskCfg,step = chapterTaskVoApi:getGuideState()
        if state and state ~= "false" and self.isType1Task == true and chapterTaskVoApi:getCurIdx() ~= "otherStep" then
            chapterTaskVoApi:stopCurStep()
        end
    	local leftTime=buildingVoApi:getUpgradeLeftTime(self.bid)

        self.progressBkg:setPosition(0,0)
        local progress = tolua.cast(self.progressBkg:getChildByTag(11),"CCProgressTimer")
	    progress:setPercentage((1-leftTime/totalTime)*100)
        local proLb=tolua.cast(self.progressBkg:getChildByTag(666),"CCLabelTTF")
        proLb:setString(GetTimeStr(leftTime))

		G_addBtn(cell, self.layerNum, ccp(G_SW*0.25,20), getlocal("cancel"), "BtnRecharge.png", "BtnRecharge_Down.png", cancleHandler, {anchorCcp=ccp(0.5,0)})

		local leftTime=buildingVoApi:getUpgradeLeftTime(bvo.id)
        local selfAlliance=allianceVoApi:getSelfAlliance()
        
        self.isFreeBtn=false
        if base.fs==1 and leftTime and leftTime > 0 and leftTime<=playerVoApi:getFreeTime() then
        	self.isFreeBtn=true
			G_addBtn(cell, self.layerNum, ccp(G_SW*0.75,20), getlocal("daily_lotto_tip_2"), "BigBtnBlue.png", "BigBtnBlue_Down.png", freeAccHandler, {anchorCcp=ccp(0.5,0)})
		elseif base.allianceHelpSwitch==1 and bsloVo.hid==nil and selfAlliance then
			G_addBtn(cell, self.layerNum, ccp(G_SW*0.75,20), getlocal("newUI_speed_lb21"), "BigBtnCyan.png", "BigBtnCyan_Down.png", seekHelpHandler, {anchorCcp=ccp(0.5,0)})
		else
			G_addBtn(cell, self.layerNum, ccp(G_SW*0.75,20), getlocal("aiTroops_lb14"), "BigBtnGreen.png", "BigBtnGreen_Down.png", superHandler, {anchorCcp=ccp(0.5,0)})
		end
	else
        local btnLbY=100
        self.progressBkg:setPosition(9990,0)
	    local lvEnabled=buildingVoApi:checkUpgradeRequire(self.bid,self.bType)
        self.buildEnable=lvEnabled
        local state,taskCfg,step = chapterTaskVoApi:getGuideState()
        local taskLvNum = 0
        if taskCfg and taskCfg.num and state and state ~= "false" and chapterTaskVoApi:getCurIdx() ~= "towerMissionDialog" then
            if taskCfg.type == "jq37" then
                taskLvNum = taskCfg.num[2]
            else
                taskLvNum = taskCfg.num[1]
            end
        end
        if state and state ~= "false" and self.isType1Task == true and (lvEnabled == false or (taskCfg and taskLvNum <= bvo.level)) and ((chapterTaskVoApi:getChapterIndex() == 1 and taskCfg.type ~= "jq20") or chapterTaskVoApi:getChapterIndex() ~= 1) then
            chapterTaskVoApi:stopCurStep()
        elseif state and state ~= "false" and taskCfg.type == "jq20" and (lvEnabled == false or (taskCfg and taskLvNum <= bvo.level)) and chapterTaskVoApi:getChapterIndex() == 1 then
            chapterTaskVoApi:setCurIdx("otherStep")
            chapterTaskGuide:toNextStep({index=1},bid,1,curIdx)
        end

        local btnX=G_SW*0.5
        if bvo.level~=0 then
            local btnStr=bvo.level==0 and "newUI_speed_lb28" or "newUI_speed_lb26"
            local costNum=self:getQuickGem()
            local btnPic=costNum==0 and "BigBtnBlue" or "BtnRecharge"
    		local qBtn=G_addBtn(cell, self.layerNum, ccp(G_SW*0.25,20), getlocal(btnStr), btnPic..".png", btnPic.."_Down.png", quickLvFun, {anchorCcp=ccp(0.5,0)})

            if costNum ~= 0 then
                local state,taskCfg,step = chapterTaskVoApi:getGuideState()
                if state and state ~= "false" and self.isType1Task == true then
                    chapterTaskVoApi:setGuideState(true,taskCfg,4)
                    chapterTaskVoApi:startCurStep()
                end
            end
            
    	    G_addSp(cell, ccp(G_SW*0.25-20, btnLbY+18), "IconGold.png", {anchorCcp=ccp(1,0.5), childNum=1})
    	    G_addLb(cell, ccp(G_SW*0.25-15, btnLbY+18), costNum, 20, {anchorCcp=ccp(0,0.5), childNum=2})
            btnX=G_SW*0.75

            local centerLevel=buildingVoApi:getBuildiingVoByBId(1).level
            if bvo.level==centerLevel and bvo.id~=1 then
                qBtn:setEnabled(false)
                local state,taskCfg,step = chapterTaskVoApi:getGuideState()
                if state and state ~= "false" and self.isType1Task == true then
                    chapterTaskVoApi:stopCurStep()
                end
            end
        end

        local btnStr=bvo.level==0 and "build" or "upgradeBuild"
        local state,taskCfg,step = chapterTaskVoApi:getGuideState()
        if state and state ~= "false" and bvo.level==0 and self.isType1Task == true then
            chapterTaskVoApi:setGuideState(true,taskCfg,5)
            chapterTaskVoApi:startCurStep()
        end
	    G_addBtn(cell, self.layerNum, ccp(btnX,20), getlocal(btnStr), "BigBtnGreen.png", "BigBtnGreen_Down.png", lvFun, {anchorCcp=ccp(0.5,0), enabled=lvEnabled})

		local buffData1 = G_findBuffData("b1")
	    self.buffData1=buffData1
	    local buildTime=buildingVoApi:getBuildingTime(self.bType, bvo.level)

	    if buffData1 then
	    	local newTime=buildingVoApi:getBuildingTime(self.bType, bvo.level, buffData1 and buffData1.rate)
	        G_addSp(cell, ccp(btnX-52, btnLbY+18), "newUI_timeIcon.png", {anchorCcp=ccp(1,0.5), childNum=1})
	        local makeTimeLb=G_addLb(cell, ccp(btnX-50, btnLbY+18), GetTimeStr(buildTime), 20, {anchorCcp=ccp(0,0.5), childNum=2})

	        G_addSp(cell, ccp(btnX-50, btnLbY-2+18), "redline.jpg", {anchorCcp=ccp(0,0.5), scaleX=G_getW(makeTimeLb)/4, childNum=3})
	        G_addLb(cell, ccp(btnX+30, btnLbY+18), GetTimeStr(newTime), G_getLS(22,18), {anchorCcp=ccp(0,0.5), fColor=G_ColorRed})
	    else
	        G_addSp(cell, ccp(btnX-22, btnLbY+18), "newUI_timeIcon.png", {anchorCcp=ccp(1,0.5), childNum=1})
	        G_addLb(cell, ccp(btnX-20, btnLbY+18), GetTimeStr(buildTime), 20, {anchorCcp=ccp(0,0.5), childNum=2})
	    end
	end
end

function buildCommon3:checkHcgcGuid()
    if hcgcVoApi:isOpen()==true and G_getCache("hcgc_task_guid4")=="true" then
        local centerLevel=buildingVoApi:getBuildiingVoByBId(1).level
        -- 如果打开了造船厂
        if self.bid==11 then  
            local tankLevel=buildingVoApi:getBuildiingVoByBId(11).level
            -- 主基地小于4级
            if tankLevel>=4 then
                
            elseif centerLevel<4 and centerLevel<=tankLevel then
                hcgcGuide:toNextStep(4, 4, "hcgc_task_guid4")
            else
                if tankLevel>3 then
                    G_setCache("hcgc_task_guid4", "false")
                end
                if self:getQuickGem()==0 then
                    hcgcGuide:toNextStep(4, 5, "hcgc_task_guid4")
                else
                    hcgcGuide:toNextStep(4, 6, "hcgc_task_guid4")
                end
            end
        elseif self.bid==1 then
            if centerLevel>3 then
                G_setCache("hcgc_task_guid4", "false")
            end
            if self:getQuickGem()==0 then
                hcgcGuide:toNextStep(4, 5, "hcgc_task_guid4")
            else
                hcgcGuide:toNextStep(4, 6, "hcgc_task_guid4")
            end
        end
    end
end

function buildCommon3:initOtherBtn(cell, cellH)
	local bvo=buildingVoApi:getBuildiingVoByBId(self.bid)
	local addy=cellH
    if G_is5x(1, 0)==0 then
        addy=addy+120
    end
	local btnPos=ccp(484,addy-400)
	local btnPosTb={ccp(537,addy-373), ccp(434,addy-431)}
    if self.bType == 7 and base.baseSkinSwitch2 == 1 then
        local entropyIsOpen = entropyVoApi:checkSwitchOpen()
        local skinBtnPos = btnPos
        if entropyIsOpen then
            skinBtnPos = btnPosTb[1]
        end
        -- 进入基地皮肤装扮界面
        local function onEnterBaseSkin()
			if G_checkClickEnable()==false then
				do return end
			else
				base.setWaitTime=G_getCurDeviceMillTime()
			end
			baseSkinVoApi:showMainDialog(self.layerNum+1)
        end
        G_addBtn(cell, self.layerNum, skinBtnPos, "", "new_build_btn2.png", "new_build_btn2.png", onEnterBaseSkin, {anchorCcp=ccp(0.5,0)})
        -- 皮肤负熵界面
        if entropyIsOpen then
            local function showEntropy()
                if G_checkClickEnable()==false then
                    do return end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end

                entropyVoApi:showMainDialog(self.layerNum+1)
            end
            G_addBtn(cell, self.layerNum, btnPosTb[2], "", "new_build_btn4.png", "new_build_btn4.png", showEntropy, {anchorCcp=ccp(0.5,0)})
        end
    elseif self.bType < 4 then
	    --拆除按钮
	    local function chaiHandler()
			PlayEffect(audioCfg.mouseClick)
			local function chai()
				local function serverRemove(fn,data)
					if base:checkServerData(data)==true then
					    buildingVoApi:removeBuild(self.bid)
                        self.closeFun()
					end
				end
				socketHelper:removeBuild(self.bid,self.bType,serverRemove)    
			end
	        require "luascript/script/game/scene/gamedialog/allianceDialog/allianceSmallDialog"
	        allianceSmallDialog:initOKDialog(chai,getlocal("BuildBoard_remove_prompt"),self.layerNum+1)       
	    end

	    if self.bType == 4 then
          	G_addBtn(cell, self.layerNum, btnPos, "", "new_build_btn1.png", "new_build_btn1.png", chaiHandler, {anchorCcp=ccp(0.5,0)})
        else
        	G_addBtn(cell, self.layerNum, btnPosTb[1], "", "new_build_btn1.png", "new_build_btn1.png", chaiHandler, {anchorCcp=ccp(0.5,0)})
			--移动按钮
			local function moveHandler()
				PlayEffect(audioCfg.mouseClick)
				if bvo.status == 1 then
					buildingVoApi:setMovingBuildId(self.bid)
                    self.closeFun()
				end
			end
			G_addBtn(cell, self.layerNum, btnPosTb[2], "", "new_build_btn3.png", "new_build_btn3.png", moveHandler, {anchorCcp=ccp(0.5,0)})
        end
    elseif self.bType == 21 then

        local function showAttHandler()
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            relicVoApi:showBuildUpDisplaySD(self.layerNum+1,self)
        end
        -- 总属性加成
        local btnItem1 = G_addBtn(self.bgLayer, self.layerNum, ccp(45, G_SH-80-45), nil, "relic_btnAtt.png","relic_btnAtt.png", showAttHandler, {useBtn6=true, anchorCcp=ccp(0.5,0.5), childNum=1, touchNum=6})

        local monthCardBtnItem = G_addSp(cell, ccp(G_SW,485), "relic_month_dui.png", {noTouch=true, anchorCcp=ccp(1,0), childNum=10})

        local function clickMonthHandler()
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            relicVoApi:showMonthCardSD(self.layerNum+1,self)
        end
        local touchSp = G_addSp(monthCardBtnItem, ccp(79, G_getH(monthCardBtnItem)-134), "relic_month_lock.png", {layerNum=self.layerNum, touchNum=6, callFun=clickMonthHandler, anchorCcp=ccp(0.5,0.5), childNum=1})
        touchSp:setVisible(false)

        local nameBgSp = G_addSp(cell, ccp(G_getPx(monthCardBtnItem)-G_getW(monthCardBtnItem)*0.5, G_getPy(monthCardBtnItem)+65), "relic_month_nameBg1.png", {noTouch=true, anchorCcp=ccp(0.5,1), childNum=11})

        G_addWrapLb(nameBgSp, ccp(G_getW(nameBgSp)/2,G_getH(nameBgSp)-18), getlocal("relic_month_name1"), G_getLS(20,16), 130, {anchorCcp=ccp(0.5, 0.5), childNum=1, lbType="center", lbTypeV="center", fColor=ccc3(183,247,255)})

        local activeFlag, leftTime = relicVoApi:checkMonthActive()
        if activeFlag == true then
            self.relicMonthTimeLb = G_addWrapLb(nameBgSp, ccp(G_getW(nameBgSp)/2,G_getH(nameBgSp)+2), getlocal("activity_v1_nhsc_tab2_time_left",{GetTimeStr(leftTime)}), G_getLS(20,16), 140, {anchorCcp=ccp(0.5, 0), childNum=1, lbType="center", lbTypeV="bottom", fColor=G_ColorEquipGreen, isBold=true})

            local relicMonthRwdBoxSp = G_addSp(cell, ccp(G_SW-6, G_getPy(nameBgSp)+75), "relic_month_dailyRwd.png", {noTouch=true, anchorCcp=ccp(1,0.56), childNum=11})

            local function clickMonthRwdHandler()
                if G_checkClickEnable()==false then
                    do return end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)

                if relicVoApi:checkMonthDailyRwdGet() == false then
                    local function rCallBack()
                        if G_isNull(self.relicMonthRwdLb) == false then
                            self.relicMonthRwdLb:setString(getlocal("activity_hadReward"))
                        end
                    end
                    relicVoApi:requestMonthReward(rCallBack)
                end
            end
            local touchSp = G_addSp(relicMonthRwdBoxSp, getCenterPoint(relicMonthRwdBoxSp), "relic_month_dailyRwd.png", {layerNum=self.layerNum, touchNum=6, callFun=clickMonthRwdHandler, anchorCcp=ccp(1,0.56), childNum=1})
            touchSp:setVisible(false)

            local rwdStr = relicVoApi:checkMonthDailyRwdGet() == true and getlocal("activity_hadReward") or getlocal("canReward")
            self.relicMonthRwdLb = G_addWrapLb(relicMonthRwdBoxSp, ccp(39,11), rwdStr, G_getLS(18,15), 60, {anchorCcp=ccp(0.5, 0.5), childNum=1, lbType="center", lbTypeV="center", fColor=G_newGoldColor})
        else
            local lockSp = G_addSp(monthCardBtnItem, ccp(79, G_getH(monthCardBtnItem)-134), "relic_month_lock.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=11})
        end
	end
end

-- 根据建筑id判断用哪种buff，造船和该船的buff不一样
function buildCommon3:tick()
    if self:isMaxLv()==true then
        if self.maxBkg==nil then
            self:showMaxLv()
        end
        do return end
    end

	local bvo=buildingVoApi:getBuildiingVoByBId(self.bid)

	if self.speedUpSmallDialog then
        self.speedUpSmallDialog:tick()
    end

    -- 当资源买够了，重置建造按钮状态
    if self.resPanel then
        local isAllOk=self.resPanel:tick_build()

        if isAllOk==true and isAllOk~=self.buildEnable then
            self:refreshBtn()
        end

        if self.buildState~=bvo.status then
            self.buildState=bvo.status
            self.buildLvLb:setString(G_LV()..bvo.level)
            self.resPanel:setBuildVo(bvo)
            self:refreshBtn()
        end
    end

    self:refreshListTv()
    self:refreshProGress()
    

	if bvo.status~=2 then
	    local buffData1 = G_findBuffData("b1")
	    if buffData1~=self.buffData1 and (self.buffData1==nil or buffData1==nil) then
	    	self:refreshBtn()
	    end
	end
end

-- 刷新按钮状态
function buildCommon3:refreshBtn()
    if self.tv then
        self.tv:reloadData()
    end
end

-- 刷新进度条
function buildCommon3:refreshProGress()
    local bvo=buildingVoApi:getBuildiingVoByBId(self.bid)
    local totalTime=buildingVoApi:getUpgradingTotalUpgradeTime(self.bid)
    if bvo.status==2 and totalTime then
        local leftTime=buildingVoApi:getUpgradeLeftTime(self.bid)
        self.progressBkg:setPosition(0,0)
        local progress = tolua.cast(self.progressBkg:getChildByTag(11),"CCProgressTimer")
        progress:setPercentage((1-leftTime/totalTime)*100)
        local proLb=tolua.cast(self.progressBkg:getChildByTag(666),"CCLabelTTF")
        proLb:setString(GetTimeStr(leftTime))

        local leftTime=buildingVoApi:getUpgradeLeftTime(bvo.id)
        local selfAlliance=allianceVoApi:getSelfAlliance()
        
        if self.isFreeBtn==false and base.fs==1 and leftTime and leftTime > 0 and leftTime<=playerVoApi:getFreeTime() then
            self:refreshBtn()
            do return end
        end 
    else
        self.progressBkg:setPosition(9990,0)
    end
end

-- 刷新列表tv，tick检测是否需要隐藏，判断内容是否变化
function buildCommon3:refreshListTv()
    local buildingTb2=buildingVoApi:getBuildingList()
    local isSHow=buildingSlotVoApi:getFreeSlotNum()<=0
    if isSHow and #buildingTb2>0 then
        self.listBkg:setPositionX(0)

        self.leftArrowSp:setVisible(#buildingTb2>4)
        self.rightArrowSp:setVisible(#buildingTb2>4)

        local needFresh=false
        if #self.buildingTb~=#buildingTb2 then
            needFresh=true
        else
            for k,v in pairs(self.buildingTb) do
                if v~=buildingTb2[k] and needFresh==false then
                    needFresh=true
                end
            end
        end
        if needFresh==true then
            self.buildingTb=buildingTb2
            local recordPoint=self.listTv:getRecordPoint()
            self.bListLbTb={}
            self.listTv:reloadData()
            self.listTv:recoverToRecordPoint(recordPoint)
            do return end
        end

        for k,v in pairs(self.bListLbTb) do
            local leftTime=buildingVoApi:getUpgradeLeftTime(v[2])
            v[1]:setString(GetTimeStr(leftTime))
        end
    else
        self.buildingTb={}
        self.listBkg:setPositionX(9999)
    end
end

function buildCommon3:updateUI()
	self:tick()
end

function buildCommon3:showMaxLv()
    if self.tv then
        self.tv:removeFromParentAndCleanup(true)
        self.tv=nil
    end
    if self.progressBkg then
        self.progressBkg:removeFromParentAndCleanup(true)
        self.progressBkg=nil
    end
    if self.listBkg then
        self.listBkg:removeFromParentAndCleanup(true)
        self.listBkg=nil
    end

    if self.resPanel then
        self.resPanel:dispose()
        self.resPanel=nil
    end
    if self.resPanelBkg then
        self.resPanelBkg:removeFromParentAndCleanup(true)
        self.resPanelBkg=nil
    end
    
    if self.speedUpSmallDialog then
        self.speedUpSmallDialog:close()
        self.speedUpSmallDialog = nil
    end

    local bvo=buildingVoApi:getBuildiingVoByBId(self.bid)
    self.buildLvLb:setString(G_LV()..bvo.level)

    self:initInfo(self.bgLayer, true)
    if self.maxBkg==nil then
        self.maxBkg=G_addScale9Sp(self.bgLayer, ccp(0, 0), "new_build_bkg1.png", CCRect(110, 91, 1, 1), CCSizeMake(G_SW, G_SH-800), {anchorCcp=ccp(0,0)} )
        G_addLb(self.maxBkg, ccp(G_getW(self.maxBkg)*0.5, G_getH(self.maxBkg)*0.5), getlocal("maxBuildLevel"), 22, {anchorCcp=ccp(0.5,0.5)})
    end
end

function buildCommon3:getCurDesc(bvo)
    local bType=buildingVoApi:getBuildTypeById(bvo.id)
    local bcfg=buildingCfg[bType]
    local descStr=bcfg.buildDescription
    local strTb={}

    if bvo.level<1 then
        return nil
    end

    local tmpLv=(bvo.level<1 and 1 or bvo.level)
    if bType==7 then
        local num1=Split(bcfg.produceSpeed,",")[tmpLv]
        local num2=Split(bcfg.capacity,",")[tmpLv]
        strTb[1]={getlocal(descStr.."_d1", {FormatNumber(num1)})}
        strTb[2]={getlocal(descStr.."_d2", {FormatNumber(num2)})}
    elseif bType<=5 then
        local num1=Split(bcfg.capacity,",")[tmpLv]
        local num2=Split(bcfg.produceSpeed,",")[tmpLv]
        strTb[1]={getlocal(descStr.."_d1", {FormatNumber(num1)})}
        strTb[2]={getlocal(descStr.."_d2", {FormatNumber(num2)})}
    elseif bType==6 or bType==8 or bType==14 then
        strTb[1]={getlocal(descStr.."_d1", {5*tmpLv})}
    elseif bType==10 then
        local num1=Split(bcfg.capacity,",")[tmpLv] or 0
        strTb[1]={getlocal(descStr.."_d1", {FormatNumber(num1)})}
    elseif bType==20 then
        local nzCurBuff = warAirShipVoApi:getBuildBuff(1, tmpLv)
        local xhCurBuff = warAirShipVoApi:getBuildBuff(2, tmpLv)
        -- 内政效果
        strTb[1]={getlocal("airship_build_buff1", {math.floor(tonumber(nzCurBuff)*100)})}
        -- 抽奖资源消耗
        strTb[2]={getlocal("airship_build_buff2", {math.floor(tonumber(xhCurBuff)*100)})}

    else
        strTb=nil
    end

    return strTb

    -- if bType<=5 then
    --     descStr1=getlocal(descStr.."_d1", {FormatNumber(Split(bcfg.capacity,",")[tmpLv])})
    --     descStr2=getlocal(descStr.."_d2", {FormatNumber(Split(bcfg.produceSpeed,",")[tmpLv])})
    -- elseif bType==6 or bType==8 then
    --     descStr1=getlocal(descStr.."_d1")
    --     descStr2=getlocal(descStr.."_d2")
    -- elseif bType==10 then
    --     descStr1=getlocal(descStr, {FormatNumber(Split(bcfg.capacity,",")[tmpLv])})
    -- else
    -- end

    -- return descStr1, descStr2
end

function buildCommon3:dispose()
    if self.guide4 == true and (base.isNamed and base.isNamed==0) then
    -- if true then
        chapterTaskVoApi:setCurIdx("otherStep")
        chapterTaskGuide:toNextStep({index=4},nil,1,nil)
    end
    self.guide4 = nil
	G_rp("boatImage/newUI2/newUI_build")
    if self.bType==4 or self.bType==6 or self.bType==14 then
        G_rp("boatImage/newUI2/newUI_tankFactoryEff", 1)
    elseif self.bType == 21 then
        G_rp("public/relic/relicImage2")
    end
	self.buffData1=nil
    self.isType1Task = nil

    if self.resPanel then
    	self.resPanel:dispose()
    	self.resPanel=nil
    end

	if self.speedUpSmallDialog then
        self.speedUpSmallDialog:close()
        self.speedUpSmallDialog = nil
    end

    if self.bid == 1 then
        if self.showGuide == true then --指引创建人物
           
        end
    end


    -- 引导下一步
    if (otherGuideMgr.isGuiding and otherGuideMgr.curStep and otherGuideMgr.curStep==129)then
        otherGuideMgr:toNextStep(130)
    end
end
