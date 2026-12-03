-- 间谍系统 主界面
spyMainDialog=commonDialog:new()

function spyMainDialog:new()
    local nc={
    }
    setmetatable(nc,self)
    self.__index=self

    G_ap("public/spy/spyImages")
    G_ap("public/spy/spyRoleImage")
    G_ap("public/spy/spyActionImage")
    return nc
end

function spyMainDialog:dispose()

    eventDispatcher:removeEventListener("spy.main.refresh",self.refreshListener)

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self.layerNum = nil
    self = nil

    G_rp("public/spy/spyImages")
    G_rp("public/spy/spyRoleImage")
    G_rp("public/spy/spyActionImage")
    G_rj("public/spy/spy_mainBg1.jpg")
end

function spyMainDialog:initTableView()
    self.panelLineBg:setVisible(false)
    self.spyList = spyVoApi:getSpyCfg()
    self.eachLineNum = 2
    -- 底图
    G_addSp_noPlist(self.bgLayer, "public/spy/spy_mainBg1.jpg", ccp(G_SW*0.5, G_SH-80), {anchorCcp=ccp(0.5, 1), childNum=0})
    -- i
    local paramTb = {nil,nil,nil,{spyVoApi:getCfg("searchtime")},{spyVoApi:getCfg("unionget")}}
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-30, G_SH-112), 5, "spy_main_info_",{touchNum=5, childNum=3, paramTb=paramTb})
    -- 间谍展示
    local tvY = 115
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW, G_SH-100-115),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(0,tvY)
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv,2)
    -- 按钮
    self:initBtnNode()

    local function refreshListener(event,data)
        if self:checkCanRefresh() == true then
            self:refreshSpyList()
        end
    end
    self.refreshListener=refreshListener
    eventDispatcher:addEventListener("spy.main.refresh",refreshListener)
end

function spyMainDialog:eventHandler(handler,fn,idx,cel)
    local cellH = 460
    if fn=="numberOfCellsInTableView" then
        return math.ceil((#self.spyList)/self.eachLineNum)
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        tmpSize=CCSizeMake(G_SW, cellH) 
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        for i = 1, self.eachLineNum, 1 do -- 一行两个
            local showIdx = idx * self.eachLineNum + i
            local cfgInfo = self.spyList[showIdx]
            if cfgInfo then
                local sIdx = cfgInfo.sIndex
                local quality = cfgInfo.quality
                local bgX = i == 1 and G_SW/2 - 145 or G_SW/2 + 145
                
                -- 底图
                local function spyTouch(a, b, tag)
                    if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                        if G_checkClickEnable()==false then
                            do return end
                        else
                            base.setWaitTime=G_getCurDeviceMillTime()
                        end
                        PlayEffect(audioCfg.mouseClick)
                        local trialStatus, leftTrialNum, maxTrialNum = spyVoApi:getTrialStatus(sIdx)
                        if trialStatus == 4 then
                            spyVoApi:showSpyTrainDiaog(sIdx, self.layerNum+1)
                        elseif trialStatus >=0 then
                            spyVoApi:showSXDialog(self.layerNum+1, sIdx)
                        else
                            G_showTipsDialog(spyVoApi:getSpyUnlockStr(sIdx))
                        end
                    end
                end
                local showBg = G_addSp(cell, ccp(bgX, 0), "spy_roleBg"..quality..".png", {anchorCcp=ccp(0.5, 0), childNum=0, layerNum=self.layerNum, touchNum=3, callFun=spyTouch, tag=sIdx})
                
                if quality >= 5 then
                    G_addOneEff(showBg, ccp(G_getW(showBg)/2,G_getH(showBg)/2-3), 10, "spy_eff_show_", {blendInfo={GL_SRC_ALPHA,GL_ONE}, delay = 0.1, anchorCcp=ccp(0.5, 0.5), childNum=1, scale=2})
                end

                -- 形象
                local roleSp = G_addSp(showBg, ccp(G_getW(showBg)/2, G_getH(showBg)/2-15), "spy_main_role"..sIdx..".png", {anchorCcp=ccp(0.5, 0.5), childNum=1, layerNum=self.layerNum, touchNum=3, callFun=spyTouch, tag=sIdx})

                -- 品质角标
                G_addSp(showBg, ccp(-10, G_getH(showBg)+20), "spy_quality"..quality..".png", {noTouch=true,anchorCcp=ccp(0, 1), childNum=2, scale=0.8})

                -- 解锁状态
                local trialStatus, leftTrialNum, maxTrialNum = spyVoApi:getTrialStatus(sIdx)
                if trialStatus == -1 then
                    G_addSp(roleSp, ccp(G_getW(roleSp)/2, G_getH(roleSp)/2), "spy_main_role"..sIdx..".png", {anchorCcp=ccp(0.5, 0.5), childNum=1, isGray=true})
                    G_addSp(showBg, getCenterPoint(showBg), "spy_roleLock.png", {noTouch=true,anchorCcp=ccp(0.5, 0.5), childNum=3})
                else
                    local spyInfo = spyVoApi:getSpyInfo(sIdx)
                    local lvInfo = spyInfo.lv or {0, 0, 0}
                    local lvStr = getlocal("spy_status_"..trialStatus)
                    if trialStatus == 4 and lvInfo and lvInfo[1] then
                        lvStr = G_LV()..lvInfo[1]
                    end
                    G_addWrapLb(showBg,ccp(G_getW(showBg)-60, 10),lvStr,G_getLS(20,16), 150, {fColor = ccc3(255,255,255),lbType="right",anchorCcp=ccp(1, 0)})
                end
            end
        end

        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded" then

    end
end

function spyMainDialog:initBtnNode()
    local btnY = 65
    local function attTotal()
        spyVoApi:showTotalAttSD(self.layerNum+1)
    end
    local function skill()
        spyVoApi:showSpySkillSD(self.layerNum+1)
    end
    local function gotoInfostation()
        G_closeAllCommonDialog()
        infoStationVoApi:showMainDialog(3)
    end
    local btnInfo = {
        {icon="spy_attPreview.png", pos=ccp(70, btnY), callBack=attTotal}, -- 属性
        {icon="spy_skillPreview.png", pos=ccp(G_SW-70, btnY), callBack=skill}, -- 技能
        {icon="newUI_btn7.png", pos=ccp(G_SW/2, btnY), str=getlocal("spy_goto_infostation"), callBack=gotoInfostation}  -- 寻宝
    }
    local function btnFunc(tag, obj)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        if btnInfo[tag].callBack then
            btnInfo[tag].callBack()
        end
    end

    for i = 1, #btnInfo, 1 do
        local showInfo = btnInfo[i]
        local btn = G_addBtn(self.bgLayer, self.layerNum, showInfo.pos, showInfo.str or "", showInfo.icon, showInfo.icon, btnFunc, {anchorCcp=ccp(0.5, 0.5), childNum=2, touchNum = 5, tag=i, fsize=G_getLS(20, 16)})
    end

end

function spyMainDialog:tick()
end

function spyMainDialog:refreshSpyList()
    if self:checkCanRefresh() == false then
        do return end
    end
    G_showLoginLoading()
    if self.tv then
        self.tv:reloadData()
    end
    G_cancleLoginLoading()
end
