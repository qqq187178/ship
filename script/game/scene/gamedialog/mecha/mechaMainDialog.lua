
-- 灭世机甲 主界面
mechaMainDialog=commonDialog:new()

function mechaMainDialog:new(tabIdx)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.selectCellIdx = nil
    nc.selectMechaSp = {} -- 所有机甲的大图

    G_ap("public/mecha/mechaImage")

    local cfg = mechaVoApi:getCfg("mechaBase")
    for k,v in pairs(cfg) do
        mechaVoApi:loadBodyMechaImage(k)
    end
    
    return nc
end

function mechaMainDialog:dispose()
    eventDispatcher:removeEventListener("mecha.main.refresh",self.refreshListener)
    base:removeFromNeedRefresh(self)

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil

    G_rp("public/mecha/mechaImage")
    G_rj("public/mecha/mecha_main_bkg.jpg")

    local cfg = mechaVoApi:getCfg("mechaBase")
    for k,v in pairs(cfg) do
        mechaVoApi:removeBodyMechaImage(k)
    end
end

function mechaMainDialog:resetTab()

    self.panelLineBg:setVisible(false)

    self:initContent()

    if otherGuideMgr and otherGuideMgr.isGuiding == true and otherGuideMgr.curStep == 178 then
        otherGuideMgr:toNextStep()
    end

end

function mechaMainDialog:initContent()
    if self.contentBg then
        self.contentBg:removeFromParentAndCleanup(true)
        self.contentBg = nil
    end

    self.contentBg=CCLayer:create()
    self.contentBg:setContentSize(CCSizeMake(G_SW,G_SH))
    self.contentBg:setAnchorPoint(ccp(0,0))
    self.contentBg:setPosition(0,0)
    self.bgLayer:addChild(self.contentBg, 2)

    G_addSp_noPlist(self.contentBg, "public/mecha/mecha_main_bkg.jpg", ccp(0,G_SH-85), {anchorCcp=ccp(0,1), childNum=0})
    
    local paramTb = {}
    G_addInfoBtn(self.contentBg, self.layerNum, ccp(G_SW-50, G_SH-120), 5, "mecha_info_",{touchNum=6,anchorCcp=ccp(0.5,0.5), paramTb=paramTb, childNum=1})

    local function clickStoreHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        mechaVoApi:showStoreSD(self.layerNum+1,self)
    end
    local storeItem,storeMenu,storeLb = G_addBtn(self.contentBg, self.layerNum, ccp(G_SW-50, G_SH-190), getlocal("sample_build_name_10"), "mecha_funcBtn_7.png","mecha_funcBtn_7.png", clickStoreHandler, {fsize=G_getLS(20,16),textWidth=115, textPosType=1, useBtn6=true, anchorCcp=ccp(0.5,0.5), touchNum=6, childNum=20})
    storeLb:setPositionY(G_getPy(storeLb)+20)

    self:initMechaListTv()
    self:refreshInfo()

    local function clickHandler(tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        print(tag)
        if tag == 11 then
            mechaVoApi:showPartUpMainDialog(self.layerNum+1, self.selectId)
        elseif tag == 12 then
            mechaVoApi:showUpgradeDialog(self.layerNum+1, self.selectId)
        elseif tag == 13 then
            mechaVoApi:showTalentDialog(self.layerNum+1, self.selectId)
        end
    end
    local btnItem2, btnMenu, btnLb2 = G_addBtn(self.contentBg, self.layerNum, ccp(G_SW-65, G_SH/2-75), getlocal("mecha_func_btn2"), "mecha_funcBtn_2.png","mecha_funcBtn_2.png", clickHandler, {fsize=G_getLS(20,16),textWidth=120, textPosType=1, useBtn6=true, tag=12, anchorCcp=ccp(0.5,0.5), touchNum=6, childNum=20})
    btnLb2:setPositionY(G_getPy(btnLb2)+10)
    G_addSp(btnLb2, getCenterPoint(btnLb2), "mecha_funcBtn_bg.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=-1, scale=1.2})

    local function addBtnHandler(tag,pic,btnStr,pos)
        local btnItem, btnLb = GetButtonItem6(pic,clickHandler,btnStr,G_getLS(20,16),nil,120,1)
        btnItem:setPosition(pos)
        btnMenu:addChild(btnItem)
        btnItem:setTag(tag)
        btnLb:setPositionY(G_getPy(btnLb)+10)
        G_addSp(btnLb, getCenterPoint(btnLb), "mecha_funcBtn_bg.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=-1, scale=1.2})
        return btnItem
    end
    local btnPosY = G_getPy(btnItem2)-100
    if mechaVoApi:checkControlOpen() == true then
        addBtnHandler(13,"mecha_funcBtn_3.png",getlocal("mecha_func_btn3"),ccp(G_getPx(btnItem2), btnPosY))
        btnPosY = btnPosY - 100
    end
    self.partUpBtnItem = addBtnHandler(11,"mecha_funcBtn_1.png",getlocal("mecha_func_btn1"),ccp(G_getPx(btnItem2), btnPosY))

    base:addNeedRefresh(self)

    self:switchMecha(self:getCellIdx(mechaVoApi:getBuildShowMechaId()))

    local function refreshListener(event,data)
        if self:checkCanRefresh() and data then
            if data.oType == "plan" then
                self:refreshCpu()
                self:refreshInfo()
            elseif data.oType == "upgrade" then
                self:refreshInfo(true)
            elseif data.oType == "compose" then
                self:refreshInfo(true)
                self:refreshMechaTv()
            end
        end
    end
    self.refreshListener=refreshListener
    eventDispatcher:addEventListener("mecha.main.refresh",refreshListener)
end

function mechaMainDialog:refreshInfo(noRefreshCpu)
    if self:checkCanRefresh() == false then
        do return end
    end
    if self.selectId then
        local index = self:getCellIdx(self.selectId)
        if self.selectMechaSp[self.selectId] == nil then
            local function clickMechaHandler()
                if G_checkClickEnable()==false then
                    do return end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                if otherGuideMgr and otherGuideMgr.isGuiding == true and otherGuideMgr.curStep ~= 180 then
                    do return end
                end
                mechaVoApi:showComposeDialog(self.layerNum+1, self.selectId)
            end
            self.selectMechaSp[self.selectId] = mechaVoApi:getMechaBody(self.selectId,self.contentBg,ccp(G_SW/2, G_SH/2),clickMechaHandler,self.layerNum,2)
        end
        
        if self.displayBtnItem == nil then
            local function clickDisplayHandler()
                if G_checkClickEnable()==false then
                    do return end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                if G_isNull(self.displayBtnItem) == true then
                    do return end
                end
                if self.displayBtnItem:isVisible() then
                    if mechaVoApi:getBuildShowMechaId()==self.selectId then
                        G_showTipsDialog(getlocal("mecha_buildShow_prompt"))
                    else
                        local function requestCallBack(fn,data)
                            local ret,sData=base:checkServerData(data)
                            if ret==true then
                                G_showTipsDialog(getlocal("mecha_buildShow_prompt"))
                                self:refreshInfo(true)
                                mechaVoApi:refreshBuildShowMecha()
                                eventDispatcher:dispatchEvent("mecha.hello.refresh",{})
                            end
                        end
                        socketHelper:mechaBuildShow(requestCallBack, self.selectId)
                    end
                end
            end
            self.displayBtnItem = G_addSp(self.contentBg, ccp(G_SW-50, G_SH-265), "mecha_showSwitch1.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=10}) 
            local displayTouchSp = G_addSp(self.displayBtnItem, getCenterPoint(self.displayBtnItem), "mecha_showSwitch1.png", {layerNum=self.layerNum, touchNum=6, callFun=clickDisplayHandler, anchorCcp=ccp(0.5,0.5), childNum=10})
            displayTouchSp:setVisible(false)
            self.displayBtnLb = G_addWrapLb(self.displayBtnItem, ccp(G_getW(self.displayBtnItem)/2,0), getlocal("mecha_build_display1"), G_getLS(20,16), 115, {anchorCcp=ccp(0.5,1), childNum=3, lbType="center", lbTypeV="top"})
        end

        if G_isNull(self.displayBtnItem) == false and self.selectId then
            if mechaVoApi:checkMechaCanDisplayBuild(self.selectId) == false then
                self.displayBtnItem:setVisible(false)
            else
                self.displayBtnItem:setVisible(true)
            end
            if G_isNull(self.displayBtnLb) == false then
                if mechaVoApi:getBuildShowMechaId()==self.selectId then
                    G_changeSprite(self.displayBtnItem, "mecha_showSwitch2.png")
                    self.displayBtnLb:setString(getlocal("mecha_build_display1"))
                else
                    G_changeSprite(self.displayBtnItem, "mecha_showSwitch1.png")
                    self.displayBtnLb:setString(getlocal("mecha_build_display2"))
                end
            end
        end

        for k,v in pairs(self.selectMechaSp) do
            if k == self.selectId then
                v:setVisible(true)
            else
                v:setVisible(false)
            end
        end

        if noRefreshCpu ~= true then
            self:refreshCpu()
        end

        if self.nameBgSp == nil then
            self.nameBgSp = G_addSp(self.contentBg, ccp(0,G_SH-90), "mecha_nameBg.png", {layerNum=self.layerNum, touchNum=5, anchorCcp=ccp(0,1), childNum=10}) 
            local pointSp1 = G_addSp(self.nameBgSp, ccp(20,G_getH(self.nameBgSp)-20), "mecha_cell_diff.png", {noTouch=true, anchorCcp=ccp(1,0.5), childNum=10})
            local pointSp2 = G_addSp(self.nameBgSp, ccp(20,G_getH(self.nameBgSp)/2), "mecha_cell_diff.png", {noTouch=true, anchorCcp=ccp(1,0.5), childNum=10})
            local pointSp3 = G_addSp(self.nameBgSp, ccp(20,20), "mecha_cell_diff.png", {noTouch=true, anchorCcp=ccp(1,0.5), childNum=10})
            self.nameLb = G_addLb(self.nameBgSp, ccp(25,G_getPy(pointSp1)), mechaVoApi:getMechaNameStr(self.selectId).." "..G_LV()..mechaVoApi:getMechaLv(self.selectId), G_getLS(22,18), {anchorCcp=ccp(0,0.5), childNum=3})
            
            local function clickAttrShowHandler()
                if G_checkClickEnable()==false then
                    do return end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                mechaVoApi:showMechaAttrDetailSD(self.layerNum+1,self,self.selectId)
            end
            local spTypeIconPic = "mecha_attackType_"..mechaVoApi:getMechaSpType(self.selectId)..".png"
            self.spTypeIconSp = G_addSp(self.nameBgSp, ccp(G_getW(self.nameBgSp)-5, G_getH(self.nameBgSp)-5), spTypeIconPic, {noTouch=true, anchorCcp=ccp(1,1), childNum=3})
            self.spTypeIconSp:setScale(0.9)
            local spTypeTouchSp = G_addSp(self.spTypeIconSp, getCenterPoint(self.spTypeIconSp), spTypeIconPic, {layerNum=self.layerNum, touchNum=6, callFun=clickAttrShowHandler, anchorCcp=ccp(0.5,0.5), childNum=1})
            spTypeTouchSp:setVisible(false)

            local scheduleLb = G_addWrapLb(self.nameBgSp, ccp(25,G_getPy(pointSp2)), getlocal("mecha_make_schedule"), G_getLS(22,18), 120, {anchorCcp=ccp(0,0.5), childNum=3, lbType="left", lbTypeV="center"})
            self.scheduleProBar = AddProgramTimer(self.nameBgSp,ccp(G_getPx(scheduleLb)+G_getW(scheduleLb)+65, G_getPy(scheduleLb)),211,222,nil,"mecha_bar2.png","mecha_bar1.png",233,nil,nil,nil,nil,3)
            self.scheduleProBar:setPercentage(mechaVoApi:getMechaMakeSchedule(self.selectId)*100)
            self.powerLb = G_addWrapLb(self.nameBgSp, ccp(25,G_getPy(pointSp3)), getlocal("mecha_power",{mechaVoApi:getMechaPower(self.selectId)}), G_getLS(22,18), 220, {anchorCcp=ccp(0,0.5), childNum=3, lbType="left", lbTypeV="center"})
        else
            if G_isNull(self.nameLb) == false then
                self.nameLb:setString(mechaVoApi:getMechaNameStr(self.selectId).." "..G_LV()..mechaVoApi:getMechaLv(self.selectId))
            end
            if G_isNull(self.scheduleProBar) == false then
                self.scheduleProBar:setPercentage(mechaVoApi:getMechaMakeSchedule(self.selectId)*100)
            end
            if G_isNull(self.powerLb) == false then
                self.powerLb:setString(getlocal("mecha_power",{mechaVoApi:getMechaPower(self.selectId)}))
            end
            if G_isNull(self.spTypeIconSp) == false then
                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("mecha_attackType_"..mechaVoApi:getMechaSpType(self.selectId)..".png")
                self.spTypeIconSp:setDisplayFrame(frame)
            end
        end
    end
end

function mechaMainDialog:refreshCpu()
    if self:checkCanRefresh() == false then
        do return end
    end
    if G_isNull(self.contentBg) == true then
        do return end
    end
    if self.cpuBgSp == nil then
        local function clickCpuHandler()
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            if mechaVoApi:getMechaUnlockPartNum(self.selectId) < mechaVoApi:getCfg("chipUnlock") then
                G_showTipsDialog(getlocal("mecha_upgrade_prompt1",{mechaVoApi:getCfg("chipUnlock")}))
                do return end
            end
            mechaVoApi:showCpuPlanEquipSD(self.layerNum+1,self,1,self.selectId)
        end
        self.cpuBgSp = mechaVoApi:getPlanCpuColorGroup(mechaVoApi:getMechaEquipPlan(self.selectId), self.contentBg, ccp(70, G_SH-290), self.layerNum, 6, clickCpuHandler)
    else
        mechaVoApi:refreshMechaCpuColorGroup(self.selectId, self.cpuBgSp)
    end
end

function mechaMainDialog:selectMecha(cellIdx)
    if self:checkCanRefresh() == false then
        do return end
    end
    if self.forbidTvTouchSp then
        self.forbidTvTouchSp:setPositionY(20)
    end
    local bottomCellIdx = cellIdx - 1 - math.floor(self.rowNum/2)
    local posX = 0 - bottomCellIdx * self.cellWidth
    if self.selectId ~= nil then
        self.mechaIconTb[tostring(self.selectId)]:setScale(1)
    end
    self.selectId = self:getMechaId(cellIdx)
    self.mechaIconTb[tostring(self.selectId)]:setScale(1)
    local recordPoint=self.tv:getRecordPoint()
    recordPoint.x = posX
    self.tv:recoverToRecordPoint(recordPoint)
    self:refreshInfo()
    if self.forbidTvTouchSp then
        self.forbidTvTouchSp:setPositionX(-9999)
    end
end

function mechaMainDialog:refreshMechaTv()
    if self:checkCanRefresh() == false then
        do return end
    end
    if self.forbidTvTouchSp then
        self.forbidTvTouchSp:setPositionY(20)
    end
    local recordPoint=self.tv:getRecordPoint()
    self.tv:reloadData()
    self.tv:recoverToRecordPoint(recordPoint)
    if self.forbidTvTouchSp then
        self.forbidTvTouchSp:setPositionX(-9999)
    end
end

function mechaMainDialog:getMechaId(cellIdx)
    return self.dataList[cellIdx].key
end

function mechaMainDialog:getCellIdx(mechaId)
    for k, v in pairs(self.dataList) do
        if v.key == mechaId then
            return k
        end
    end
end

function mechaMainDialog:initDataList()
    self.dataList = mechaVoApi:getMechaListSort()
    local times = math.floor(self.rowNum / 2)
    for k = 1, times, 1 do
        table.insert(self.dataList, 1, {key = "m0"})
    end
    for k = 1, times, 1 do
        table.insert(self.dataList, {key = "m0"})
    end
    self.cellNum = SizeOfTable(self.dataList)
end

function mechaMainDialog:switchMecha(index)
    G_showLoginLoading()
    self.selectCellIdx = index
    local oldMechaId = self.selectId
    self:selectMecha(index)
    self:refreshMechaStatusPic(oldMechaId)
    self:refreshMechaStatusPic(self.selectId)
    G_cancleLoginLoading()
end

function mechaMainDialog:initMechaListTv()
    local posY = G_SH - 85 - 150
    self.cellWidth = 170
    self.cellHeight = 200
    self.rowNum = 3
    self:initDataList()
    local tvWidth = self.cellWidth * self.rowNum -- 默认显示5行
    self.mechaIconTb = {}
    self.selectId = nil -- 当前选中的机甲icon
    local statusColorTb = {G_ColorWhite, G_ColorEquipGreen, G_ColorRedFlower, G_ColorEquipOrange}
    -- 显示部队列表
    local function showStoneTvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return self.cellNum
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake(self.cellWidth, self.cellHeight)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local index = idx + 1
            local mechaId = self:getMechaId(index)
            if mechaId then

                local function clickHandler(p1,p2,tag)
                    if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                        if G_checkClickEnable()==false then
                            do return end
                        else
                            base.setWaitTime=G_getCurDeviceMillTime()
                        end
                        PlayEffect(audioCfg.mouseClick)
                        local mechaStatus = mechaVoApi:getMechaStatus(mechaId)
                        if mechaStatus == 0 then
                            G_showTipsDialog(getlocal("mecha_prompt1"))
                            do return end
                        end
                        local cellIdx = tag - 100
                        if self.selectCellIdx == cellIdx then
                            do return end
                        end
                        self:switchMecha(cellIdx)
                    end
                end

                local bgPic = nil
                local mechaStatus = mechaVoApi:getMechaStatus(mechaId)
                if self.selectId == nil and mechaStatus > 0 then
                    self.selectId = mechaId
                end
                local iconBgSp = G_addSp(cell, ccp(self.cellWidth/2, self.cellHeight/2), self:getMechaStatusPic(mechaId), {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1}) 
                local touchSp = G_addSp(iconBgSp, getCenterPoint(iconBgSp), self:getMechaStatusPic(mechaId), {layerNum=self.layerNum, touchNum=3, tag=index+100, callFun=clickHandler, anchorCcp=ccp(0.5,0.5), childNum=-1})
                touchSp:setVisible(false)
                self.mechaIconTb[tostring(mechaId)] = iconBgSp

                if mechaStatus == 0 then
                    G_addSp(iconBgSp, ccp(G_getW(iconBgSp)/2,G_getH(iconBgSp)/2), "mecha_lock.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1}) 
                end

                local statusBg = G_addSp(iconBgSp, ccp(G_getW(iconBgSp)/2,G_getH(iconBgSp)*0.29), "mecha_statusBg.png", {scale=1.1, noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=2})
                local statusLb = G_addWrapLb(iconBgSp, ccp(G_getPx(statusBg),G_getPy(statusBg)), mechaVoApi:getMechaStatusStr(mechaId), G_getLS(20,16), 90, {anchorCcp=ccp(0.5,0.5), childNum=3, lbType="center", lbTypeV="center"})
                statusLb:setColor(statusColorTb[mechaStatus+1])

                local effectSp = G_addOneEff(iconBgSp, ccp(G_getW(iconBgSp)/2+2, G_getH(iconBgSp)/2-20), 10, "mecha_statusEffect_", {tag=55,delay=0.15,childNum=1,blendInfo={GL_SRC_ALPHA,GL_ONE}})
                effectSp:setVisible(false)

                if idx == 0 then
                    G_addSp(cell, ccp(0,self.cellHeight*0.5), "mecha_up_point.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=2})
                end
                G_addSp(cell, ccp(self.cellWidth,self.cellHeight*0.5), "mecha_up_point.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=2})
            end
            
            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
        elseif fn=="ccTouchEnded"  then
        end
    end
    local hd1=LuaEventHandler:createHandler(showStoneTvCallBack)
    self.tv=LuaCCTableView:createHorizontalWithEventHandler(hd1,CCSizeMake(tvWidth,self.cellHeight),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setAnchorPoint(ccp(0,0))
    local posX = (G_getW(self.contentBg)-tvWidth)/2
    self.tv:setPosition(posX,20)
    self.tv:setMaxDisToBottomOrTop(0)
    self.contentBg:addChild(self.tv)

    self.forbidTvTouchSp = G_addScale9Sp(self.contentBg, ccp(posX,-99999), "new_content_black.png", CCRect(9, 9, 1, 1), CCSizeMake(self.cellWidth, self.cellHeight), {anchorCcp=ccp(0,0), childNum=10, opacity=0, layerNum=self.layerNum, touchNum=5} )  

    local function clickArrowBtn(tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local targetIdx = self.selectCellIdx
        if tag == 11 then
            targetIdx = targetIdx - 1
        elseif tag == 12 then
            targetIdx = targetIdx + 1
        end
        local mechaId = self:getMechaId(targetIdx)
        if mechaId then
            if mechaVoApi:getMechaStatus(mechaId) == 0 then
                G_showTipsDialog(getlocal("mecha_prompt1"))
                do return end
            end
            self:switchMecha(targetIdx)
        end
    end
    local leftBtnItem = GetButtonItem6("mecha_arrow_btn.png",clickArrowBtn)
    leftBtnItem:setAnchorPoint(ccp(0.5,0.5))
    leftBtnItem:setPosition(32.5,120)

    local rightBtnItem = GetButtonItem6("mecha_arrow_btn.png",clickArrowBtn)
    rightBtnItem:setAnchorPoint(ccp(0.5,0.5))
    rightBtnItem:setRotation(180)
    rightBtnItem:setPosition(G_SW-32.5,120)

    local arrowBtn = CCMenu:createWithItem(leftBtnItem)
    arrowBtn:addChild(rightBtnItem)
    arrowBtn:setPosition(ccp(0,0))
    arrowBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    self.contentBg:addChild(arrowBtn, 10)

    leftBtnItem:setTag(11)
    rightBtnItem:setTag(12)
end

function mechaMainDialog:getMechaStatusPic(mechaId)
    local bgPic
    if mechaVoApi:getMechaStatus(mechaId) > 0 then
        local picId = 1
        if self.selectId == mechaId then
            picId = 2
        end
        bgPic = "mecha_mechaTvCell"..picId.."_"..mechaId..".png"
    else
        bgPic = "mecha_mechaTvCell0.png"
    end
    return bgPic
end

function mechaMainDialog:refreshMechaStatusPic(mechaId)
    if self:checkCanRefresh() == false then
        do return end
    end
    local sp = self.mechaIconTb[tostring(mechaId)]
    if G_isNull(sp) == false then
        G_changeSprite(sp, self:getMechaStatusPic(mechaId))
        -- 是否显示特效
        local effSp = tolua.cast(sp:getChildByTag(55), "CCSprite")
        if effSp then
            effSp:setVisible(self.selectId == mechaId)
        end
    end
end

function mechaMainDialog:tick()
    if self:checkCanRefresh() == false then
        do return end
    end
    if G_isNull(self.partUpBtnItem) == false then
        if mechaVoApi:checkPartUpCanUpgrade(self.selectId) == true then
            G_addRedPointSp(self.partUpBtnItem,ccp(55,55))
        else
            G_removeRedPointSp(self.partUpBtnItem)
        end
    end
end

function mechaMainDialog:initTableView()
    
end