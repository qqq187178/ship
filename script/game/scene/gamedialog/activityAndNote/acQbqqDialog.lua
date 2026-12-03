acQbqqDialog=commonDialog:new()

function acQbqqDialog:new(callBack)
    local nc={
        layerTab1=nil, 
        layerTab2=nil, 
        layerTab3=nil, 

        acTab1=nil,
        acTab2=nil,
        acTab3=nil,
        btnLayerNum=100,

    }
    setmetatable(nc,self)
    self.__index=self

    nc.callback=callBack
    G_ap("public/acQbqq/acQbqq")            
    return nc
end

function acQbqqDialog:dispose()
    G_rp("public/acQbqq/acQbqq")            
    G_rj("public/acQbqq/ac_qbqq_bg.jpg")

    if self.acTab1 then
        self.acTab1:dispose()
    end
    if self.acTab2 then
        self.acTab2:dispose()
    end
    if self.acTab3 then
        self.acTab3:dispose()
    end
    if self.callback then
        self.callback()
    end

    self.layerTab1=nil
    self.layerTab2=nil
    self.layerTab3=nil
    
    self.acTab1=nil
    self.acTab2=nil
    self.acTab3=nil    

    self.layerNum = nil

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end

-- function acQbqqDialog:loadingData()
--     local function realSwitchSubTab(fn,data)
-- 		local ret,sData=base:checkServerData(data)
-- 		if ret==true and sData.data.fshh then
--             if sData.data.fshh then
--                 acQbqqVoApi:updateData(sData.data.fshh)
--             end
-- 			self:resetTab()
--             self:initTableView()
-- 		end
-- 	end
-- 	socketHelper:fshh_get(realSwitchSubTab)
-- end

function acQbqqDialog:initBg()
    self.vo =  acQbqqVoApi:getAcVo()

    self.bkg = G_addSp_noPlist(self.bgLayer, "public/acQbqq/ac_qbqq_bg.jpg", ccp(G_SW / 2,G_SH-79), {anchorCcp=ccp(0.5,1)})
    
    self.banner = G_addSp(self.bgLayer, ccp(G_SW / 2,G_SH-76), "ac_qbqq_banner.png", {anchorCcp=ccp(0.5,1)})

    local timeTips=GetTTFLabel(getlocal("activity_timeLabel") .. " :",G_getLS(20,16))
    timeTips:setColor(ccc3(101,227,254))
    timeTips:setAnchorPoint(ccp(0.5,0.5))
    timeTips:setPosition(ccp(G_SW / 2,G_SH - 165))
    self.bgLayer:addChild(timeTips,4)
    self.timeTips = timeTips

    local timeStr=activityVoApi:getActivityTimeStr(self.vo.st,self.vo.et)
    local timeLabel=GetTTFLabel(timeStr,G_getLS(20,16))
    timeLabel:setAnchorPoint(ccp(0.5,0.5))
    timeLabel:setPosition(ccp(G_SW / 2, G_SH - 185))
    self.bgLayer:addChild(timeLabel,4)
    self.timeLabel = timeLabel
    local autoLimit = acQbqqVoApi:getAcCfg("autoLimit")
    local rewardList = acQbqqVoApi:getAcCfg("rewardList")
    local tb = {paramTb = {[3] = {autoLimit},[4] = {rewardList[3].point,rewardList[2].point,rewardList[1].point}},anchorCcp = ccp(1, 0.5)}
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW - 15, G_SH-175), 5, "ac_qbqq_info_v".. self.vo.appear .. "_des",tb)


    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function()end)
    touchDialogBg:setTouchPriority(-(50-1)*20-100)
    local rect=CCSizeMake(G_SW,G_VisibleSizeHeight-200)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(200)
    touchDialogBg:setAnchorPoint(ccp(0,0))
    touchDialogBg:setPosition(ccp(9999,0))
    self.bgLayer:addChild(touchDialogBg,20)
    self.touchDialogBg=touchDialogBg
    local maskLb=GetTTFLabel(getlocal("activity_over"),30)
    maskLb:setAnchorPoint(ccp(0.5, 0.5))
    maskLb:setColor(G_ColorRed)
    maskLb:setPosition(ccp(touchDialogBg:getContentSize().width*0.5,touchDialogBg:getContentSize().height*0.5))
    touchDialogBg:addChild(maskLb)
    self:setMask()

    if not acQbqqVoApi:isToday() then
        acQbqqVoApi:reset()
    end
end

function acQbqqDialog:resetTab()
    local index=0
    local xTb = {G_SW/2-210, G_SW/2, G_SW/2+210}
    for k,v in pairs(self.allTabs) do
        local  tabBtnItem=v
        local sc=1.05
        local tabY = self.bgSize.height-tabBtnItem:getContentSize().height/2-80
        tabBtnItem:setScale(sc)
        tabBtnItem:setPosition(xTb[k], tabY)

        if index==self.selectedTabIndex then
            tabBtnItem:setEnabled(false)
        end
        index=index+1
    end
    self.selectedTabIndex = 0
end

function acQbqqDialog:setMask()
    local size = SizeOfTable(self.allTabs)
    if acQbqqVoApi:isRewardTime()==true and self.selectedTabIndex ~= (size-1) then
        self.touchDialogBg:setVisible(true)
        self.touchDialogBg:setPosition(ccp(0,0))
    else
        self.touchDialogBg:setVisible(false)
        self.touchDialogBg:setPosition(ccp(9999,0))
    end
end

function acQbqqDialog:refreshRedPoint()
    for key, value in pairs(self.allTabs) do
        local able = false
        if key == 2 then
            able = acQbqqVoApi:checkTaskReward()
        elseif key == 3 then
            able = acQbqqVoApi:hasRankR()
        end
        self:setNewIconTipVisibleByIdx(able,key)
    end
end

function acQbqqDialog:initTableView()
    if self.specialTabBtn then
        self.specialTabBtn:setTouchPriority(-(self.layerNum-1)*20-7)
    end
    if self.closeBtn then
        self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-7)
    end

    self.panelLineBg:setOpacity(0)
    self:tabClick(0)
end

function acQbqqDialog:tabClick(idx,isEffect)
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

function acQbqqDialog:hideTabAll()
    for i=1,3,1 do
        if self then
            if (self["layerTab"..i]~=nil) then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end
function acQbqqDialog:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType==nil then
        tabType=1
    end

    local function reqCallFunc(rankInfo)
        local data = rankInfo or {}
        self:switchTab(tabType, data)
        self:refreshRedPoint()
    end
    if tabType == 3 then
        acQbqqVoApi:requestRankData(reqCallFunc)
    else
        reqCallFunc()
    end
end

function acQbqqDialog:switchTab(tabType, rankInfo)
    if tabType==nil then
        tabType=1
    end
    if self["acTab"..tabType]==nil then
        local tab
            if(tabType==1)then
                tab=acQbqqTab1:new()
            elseif(tabType==2)then
                tab=acQbqqTab2:new()
            elseif(tabType==3)then
                tab=acQbqqTab3:new()            
            end
        self["acTab"..tabType]=tab
        self["layerTab"..tabType]=tab:init(self.layerNum,self)
        self.bgLayer:addChild(self["layerTab"..tabType],10)
    end
    for i=1,3,1 do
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
    self.banner:setVisible(tabType ~= 1)
    local timeStr
    if tabType == 3 then
        timeStr=activityVoApi:getActivityTimeStr(self.vo.et - 86400,self.vo.et)
    else
        timeStr=activityVoApi:getActivityTimeStr(self.vo.st,self.vo.et - 86400)
    end
    self.timeLabel:setString(timeStr)
    self:setMask()
end

function acQbqqDialog:tick()
    local vo = acQbqqVoApi:getAcVo()
    if vo == nil or activityVoApi:isStart(vo) == false then
        self:close()
        do return end
    end
    if self and self.bgLayer then
        for i=1,3,1 do
            if self["acTab"..i]~=nil and self["acTab"..i].tick then
                self["acTab"..i]:tick()
            end
        end
        self:setMask()
    end
end




