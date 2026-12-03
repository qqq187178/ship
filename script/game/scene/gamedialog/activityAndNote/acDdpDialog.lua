acDdpDialog=commonDialog:new()
function acDdpDialog:new(callBack)
    local nc={
        layerTab1=nil, 
        layerTab2=nil, 

        acTab1=nil,
        acTab2=nil,
        btnLayerNum=100,

    }
    setmetatable(nc,self)
    self.__index=self
    G_ap("public/acDdp/acDdp")  
    G_ap("public/acDdp/acDdpEffect")  
    G_ap("public/acYlc/acYlc")               --重玩按钮  
    G_ap("public/acFtyx/acFtyx1")            --自己排名底图
    G_ap("public/acBbw/acBbwImages2021")     --排行榜
    nc.callback=callBack
    return nc
end

function acDdpDialog:dispose()
    G_rp("public/acDdp/acDdp")  
    G_rp("public/acDdp/acDdpEffect")  
    G_rp("public/acYlc/acYlc")               --重玩按钮  
    G_rp("public/acFtyx/acFtyx1")            --自己排名底图
    G_rp("public/acBbw/acBbwImages2021")     --排行榜
    if self.acTab1 then
        self.acTab1:dispose()
    end
    if self.acTab2 then
        self.acTab2:dispose()
    end
    if self.callback then
        self.callback()
    end

    self.layerTab1=nil
    self.layerTab2=nil
    
    self.acTab1=nil
    self.acTab2=nil

    self.layerNum = nil

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end

function acDdpDialog:loadingData()
    local function realSwitchSubTab(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data.ddp then
            if sData.data.ddp then
                acDdpVoApi:updateData(sData.data.ddp)
            end
			self:resetTab()
            self:initTableView()
		end
	end
	socketHelper:ddp_get(realSwitchSubTab)
end

function acDdpDialog:initBg()
    self.vo =  acDdpVoApi:getAcVo()
    local str = "public/acDdp/ac_ddp_bg_v" .. self.vo.appear .. ".jpg"
    local xxBkg =CCSprite:create(str)
    xxBkg:setAnchorPoint(ccp(0,1))
    xxBkg:setPosition(0,G_SH- 79)
    self.bgLayer:addChild(xxBkg)
    self.bkg = xxBkg

    local timeTips=GetTTFLabel(getlocal("activity_timeLabel") .. " :",G_getLS(20,16))
    timeTips:setColor(ccc3(101,227,254))
    timeTips:setAnchorPoint(ccp(0.5,0.5))
    timeTips:setPosition(ccp(G_SW / 2,G_SH - 180))
    self.bgLayer:addChild(timeTips,4)
    self.timeTips = timeTips

    local timeStr=activityVoApi:getActivityTimeStr(self.vo.st,self.vo.et)
    local timeLabel=GetTTFLabel(timeStr,G_getLS(20,16))
    timeLabel:setAnchorPoint(ccp(0.5,0.5))
    timeLabel:setPosition(ccp(G_SW / 2,G_getPy(timeTips) - 23))
    self.bgLayer:addChild(timeLabel,4)
    self.timeLabel = timeLabel
    local tb = {paramTb = {[6] = {}},anchorCcp = ccp(1, 0.5)}
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW - 10, G_SH-193), 8, "ac_ddp_info_v".. self.vo.appear .. "_des",tb)
end

function acDdpDialog:resetTab()
    local index=0
    local xTb = {G_SW/2-210, G_SW/2, G_SW/2+210}
    for k,v in pairs(self.allTabs) do
        local  tabBtnItem=v
        local sc=1.05
        local tabY = self.bgSize.height-tabBtnItem:getContentSize().height/2-80
        tabBtnItem:setScale(sc)
        if index == 0 then
            tabBtnItem:setPosition(tabBtnItem:getContentSize().width / 2 + 20,tabY)
        elseif index == 1 then
            tabBtnItem:setPosition(tabBtnItem:getContentSize().width / 2 + 24 + tabBtnItem:getContentSize().width,tabY)
        end
        -- tabBtnItem:setPosition(xTb[k], tabY)

        if index==self.selectedTabIndex then
            tabBtnItem:setEnabled(false)
        end
        index=index+1
    end
    self.selectedTabIndex = 0
end

function acDdpDialog:refreshRedPoint()
    for key, value in pairs(self.allTabs) do
        local able = false
        if key == 1 then
            -- able = acDdpVoApi:isGetChargeReward()
        elseif key == 3 then
            -- able = acDdpVoApi:getTaskRedPoint() or acDdpVoApi:boxCanReward()
        end
        -- self:setNewIconTipVisibleByIdx(able,key)
    end
end
function acDdpDialog:initTableView()
    if self.specialTabBtn then
        self.specialTabBtn:setTouchPriority(-(self.layerNum-1)*20-7)
    end
    if self.closeBtn then
        self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-7)
    end

    self.panelLineBg:setOpacity(0)
    self:tabClick(0)
end

function acDdpDialog:tabClick(idx,isEffect)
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

function acDdpDialog:hideTabAll()
    for i=1,2,1 do
        if self then
            if (self["layerTab"..i]~=nil) then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end
function acDdpDialog:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType==nil then
        tabType=1
    end

    local function reqCallFunc(rankInfo)
        local data = rankInfo or {}
        self:switchTab(tabType, data)
        self:refreshRedPoint()
    end
    if tabType == 2 then
        acDdpVoApi:requestRankData(reqCallFunc)
    else
        reqCallFunc()
    end
end

function acDdpDialog:switchTab(tabType, rankInfo)
    if tabType==nil then
        tabType=1
    end
    if self["acTab"..tabType]==nil then
        local tab
            if(tabType==1)then
                tab=acDdpTab1:new()
            elseif(tabType==2)then
                tab=acDdpTab2:new()
            end
        self["acTab"..tabType]=tab
        self["layerTab"..tabType]=tab:init(self.layerNum,self)
        self.bgLayer:addChild(self["layerTab"..tabType],10)
    end
    for i=1,2,1 do
        if(i==tabType)then
            if(self["layerTab"..i]~=nil)then
                self["layerTab"..i]:setPosition(ccp(0,0))
                self["layerTab"..i]:setVisible(true)
                if self["acTab"..tabType].updateUI then
                    self["acTab"..tabType]:updateUI(rankInfo)
                end
            end
        else
            if(self["layerTab"..i]~=nil)then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
    self.bkg:setVisible(tabType == 1)
    local timeStr
    if tabType == 1 then
        timeStr=activityVoApi:getActivityTimeStr(self.vo.st,self.vo.et - 86400)
    else
        timeStr=activityVoApi:getActivityTimeStr(self.vo.st,self.vo.et)
    end
    self.timeLabel:setString(timeStr)
end

function acDdpDialog:tick()
    local vo = acDdpVoApi:getAcVo()
    if vo == nil or activityVoApi:isStart(vo) == false then
        self:close()
        do return end
    end
    if self and self.bgLayer then
        for i=1,2,1 do
            if self["acTab"..i]~=nil and self["acTab"..i].tick then
                self["acTab"..i]:tick()
            end
        end
    end
end

-- function acDdpDialog:update()
--     if self.acTab1 then
--         self.acTab1:updateUI()
--     end
--     if self.acTab2 then
--         self.acTab2:updateUI()
--     end
--     if self.acTab3 then
--         self.acTab3:updateUI()
--     end
-- end


