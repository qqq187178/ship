acZjbpDialog=commonDialog:new()

function acZjbpDialog:new()
    local nc = {
        layerTab1 = nil,
        layerTab2 = nil,
        
        rtTab1 = nil,
        rtTab2 = nil,
    }
    setmetatable(nc, self)
	self.__index=self
    G_ap("public/acZjbp/acZjbp")
    G_ap("public/acYjxd/acYjxd1")
    G_ap("public/acXzzz/acXzzzEff")
    G_ap("public/acXzzz/acXzzzImages")
    G_ap("boatImage/newUI2/newUI_build")
    G_ap("public/acBbw/acBbwImages2021")
	return nc
end	

function acZjbpDialog:initBg()
    self.panelLineBg:setVisible(false)
    self.task_banner = G_addSp_noPlist(self.bgLayer, "public/acZjbp/ac_zjbp_task_banner.jpg", ccp(0,G_SH-555), {anchorCcp=ccp(0,0)})
    self.rank_banner = G_addSp_noPlist(self.bgLayer, "public/acZjbp/ac_zjbp_rank_banner.jpg", ccp(0,G_SH-375), {anchorCcp=ccp(0,0)})
   
    local timeTips=GetTTFLabel(getlocal("activity_timeLabel") .. " :",G_getLS(20,16))
    timeTips:setColor(ccc3(101,227,254))
    timeTips:setAnchorPoint(ccp(0.5,0.5))
    timeTips:setPosition(ccp(180,G_SH - 180))
    self.bgLayer:addChild(timeTips)

    local vo= acZjbpVoApi:getAcVo()
    local timeStr=activityVoApi:getActivityTimeStr(vo.st,vo.et - 86400)
    local timeLabel=GetTTFLabel(timeStr,G_getLS(20,16))
    timeLabel:setAnchorPoint(ccp(0,0.5))
    timeLabel:setPosition(ccp(G_getPx(timeTips) + G_getW(timeTips) / 2, G_SH - 180))
    self.bgLayer:addChild(timeLabel)
    self.timeLabel = timeLabel

    self.text_floor =G_addSp(self.bgLayer, ccp(0,G_SH-375), "ac_zjbp_txt_floor.png", {anchorCcp=ccp(0,0)})

    local str = getlocal("ac_zjbp_task_tips",{[1] = 5,[2] = vo.acCfg.cost})
    self.task_des=G_addWrapLb(self.bgLayer,ccp(15,G_SH - 340),str,20,400,{anchorCcp=ccp(0, 0.5),lbType="left"})

    local tb = {paramTb = {[3] = {vo.acCfg.rankList[1].pointNeed}}, anchorCcp = ccp(1, 0.5)}
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW - 40, G_SH-180), 4, "ac_zjbp_info_des",tb)

    if base.tjlb ~= 0 then
        local function jumpFunc()
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            G_closeAllCommonDialog()
            mainUiQuickBtn:showDailyHappy("tjlb")
        end
        local btn_tjlb,btn_tjlbMenu = G_addBtn(self.bgLayer, self.layerNum + 10, ccp(G_SW - 45, G_SH- 320), "", "ac_xzzz_iconTjlb.png", "ac_xzzz_iconTjlb.png", jumpFunc, {anchorCcp=ccp(0.5, 0.5),childNum = 10})
        local enterSp = G_addOneEff(btn_tjlb, ccp(G_getW(btn_tjlb)/2, G_getH(btn_tjlb)/2+15), 9, "ac_xzzz_tjlbEff", {anchorCcp=ccp(0.5, 0.5),delay=0.1,startIdx=0,blendInfo={GL_SRC_ALPHA, GL_ONE},scale=1})
        G_addLb(btn_tjlb, ccp(G_getW(btn_tjlb)/2,5), getlocal("activity_tjlb_title"), G_getLS(20, 18), {anchorCcp = ccp(0.5, 1),childNum=3})
        self.btn_tjlbMenu = btn_tjlbMenu
    end

    self.nweBkg = G_addSp_noPlist(self.bgLayer,"public/ac_newBkg.jpg",ccp(G_SW/2,0),{anchorCcp=ccp(0.5,0), childNum=0})
end

function acZjbpDialog:resetTab()
    local index = 0
    for k, v in pairs(self.allTabs) do
        local tabBtnItem = v
        if index == 0 then
            tabBtnItem:setPosition(tabBtnItem:getContentSize().width / 2 + 20,G_SH - 120)
        elseif index == 1 then
            tabBtnItem:setPosition(tabBtnItem:getContentSize().width / 2 + 24 + tabBtnItem:getContentSize().width, G_SH - 120)
        end
        if index == self.selectedTabIndex then
            tabBtnItem:setEnabled(false)
        end
        index = index + 1
    end
    self.selectedTabIndex = 0
end

function acZjbpDialog:initTableView()
    self:tabClick(0)
end

function acZjbpDialog:tabClick(idx, isEffect)
    if isEffect==false then
    else
        PlayEffect(audioCfg.mouseClick)
    end
    local function callBack()
        for k,v in pairs(self.allTabs) do
            if v:getTag()==idx then
                v:setEnabled(false)
                self:getDataByIdx(idx+1)
                self.selectedTabIndex=idx
            else
                v:setEnabled(true)
            end
        end
    end
    callBack()
end

function acZjbpDialog:getDataByIdx(tabType)
    if tabType == nil then
        tabType = 1
    end
    local function reqCallFunc(rankInfo)
        self:switchTab(tabType)
    end
    if tabType == 1 then 
        acZjbpVoApi:getZjbpTaskData(reqCallFunc)
    elseif tabType == 2 then
        acZjbpVoApi:getZjbpRankData(reqCallFunc)
    end
end

function acZjbpDialog:switchTab(tabType)
    if tabType == nil then
        tabType = 1
    end
    if self["rtTab"..tabType] == nil then
        local tab
        if(tabType == 1)then
            tab = acZjbpTab1:new()
        elseif(tabType == 2)then
            tab = acZjbpTab2:new()
        end
        self["rtTab"..tabType] = tab
        self["layerTab"..tabType] = tab:init(self.layerNum, self)
        self.bgLayer:addChild(self["layerTab"..tabType], 10)
    end
    for i = 1, 2 do
        if(i == tabType)then
            if(self["layerTab"..i] ~= nil)then
                self["layerTab"..i]:setPosition(ccp(0, 0))
                self["layerTab"..i]:setVisible(true)
                if self["rtTab"..tabType].updateUI then
                    self["rtTab"..tabType]:updateUI()
                end
            end
        else
            if(self["layerTab"..i] ~= nil)then
                self["layerTab"..i]:setPosition(ccp(999333, 0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
    local vo= acZjbpVoApi:getAcVo()
    if tabType == 1 then
        self.nweBkg:setVisible(true)
        self.task_banner:setVisible(true)
        self.rank_banner:setVisible(false)
        self.text_floor:setPositionY(G_SH - 555)
        self.task_des:setPositionY(G_SH - 520)
        if self.btn_tjlbMenu then
            self.btn_tjlbMenu:setPositionY(G_SH - 505)
        end
        self.task_des:setString( getlocal("ac_zjbp_task_tips",{[1] = 5,[2] = vo.acCfg.cost}))
        local timeStr=activityVoApi:getActivityTimeStr(vo.st,vo.et - 86400)
        self.timeLabel:setString(timeStr)
    else
        self.nweBkg:setVisible(false)
        self.task_banner:setVisible(false)
        self.rank_banner:setVisible(true)
        self.text_floor:setPositionY(G_SH - 375)
        self.task_des:setPositionY(G_SH - 340)
        if self.btn_tjlbMenu then
            self.btn_tjlbMenu:setPositionY(G_SH - 320)
        end
        self.task_des:setString( getlocal("ac_zjbp_rank_tips"))
        local timeStr=activityVoApi:getActivityTimeStr(vo.et - 86400,vo.et)
        self.timeLabel:setString(timeStr)
    end
end

function acZjbpDialog:tick()
    local vo=acZjbpVoApi:getAcVo()
      if activityVoApi:isStart(vo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
          if self then
              self:close()
              do return end
          end
      else
          if self.rtTab1 and self.rtTab1.tick then
            self.rtTab1:tick()
          end
      end
end

function acZjbpDialog:dispose()
    G_rp("public/acZjbp/acZjbp")
    G_rp("public/acYjxd/acYjxd1")
    G_rp("public/acXzzz/acXzzzEff")
    G_rp("public/acXzzz/acXzzzImages")
    G_rp("boatImage/newUI2/newUI_build")
    G_rp("public/acBbw/acBbwImages2021")
    G_rj("public/ac_newBkg.jpg")
    G_rj("public/acZjbp/ac_zjbp_task_banner.jpg")
    G_rj("public/acZjbp/ac_zjbp_rank_banner.jpg")
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
