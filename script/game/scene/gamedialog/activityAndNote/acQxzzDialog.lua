acQxzzDialog=commonDialog:new()

function acQxzzDialog:new(callBack)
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
    G_ap("public/acQxzz/acQxzz")   
    return nc
end

function acQxzzDialog:dispose()
    G_rp("public/acQxzz/acQxzz")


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

function acQxzzDialog:loadingData()
    local function realSwitchSubTab(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data.qxzz then
            if sData.data.qxzz then
                acQxzzVoApi:updateData(sData.data.qxzz)
            end
			self:resetTab()
            self:initTableView()
		end
	end
	socketHelper:qxzz_get(realSwitchSubTab)
end

function acQxzzDialog:initBg()
    self.vo = acQxzzVoApi:getAcVo()

    local st1, et1 = self.vo.st,self.vo.et - 86400
    local activeTimeLb = G_addWrapLb(self.bgLayer, ccp(G_SW/2-100,G_SH-170), getlocal("activity_timeLabel"), G_getLS(20,18), 200, {anchorCcp=ccp(1,0), childNum=5, lbType="right", lbTypeV="bottom", fColor=ccc3(204,255,255), isBold=true})
    local activeTimeLb2 = G_addWrapLb(self.bgLayer, ccp(G_getPx(activeTimeLb)+10,G_getPy(activeTimeLb)+G_getH(activeTimeLb)/2), activityVoApi:getActivityTimeStr(st1, et1 - 1), G_getLS(20,18), 400, {anchorCcp=ccp(0,0.5), childNum=5, lbType="left", lbTypeV="top", isBold=true})
    
    local st2, et2 = self.vo.et - 86400,self.vo.et
    local rewardTimeLb = G_addWrapLb(self.bgLayer, ccp(G_SW/2-100,G_SH-173), getlocal("recRewardTime"), G_getLS(20,18), 200, {anchorCcp=ccp(1,1), childNum=5, lbType="right", lbTypeV="top", fColor=ccc3(204,255,255), isBold=true})
    local rewardTimeLb2 = G_addWrapLb(self.bgLayer, ccp(G_getPx(activeTimeLb)+10,G_getPy(rewardTimeLb)-G_getH(rewardTimeLb)/2), activityVoApi:getActivityTimeStr(st2, et2), G_getLS(20,18), 400, {anchorCcp=ccp(0,0.5), childNum=5, lbType="left", lbTypeV="top", isBold=true})

    self.timeTips = activeTimeLb
    self.timeLabel = activeTimeLb2
    self.timeTips2 = rewardTimeLb
    self.timeLabel2 = rewardTimeLb2
    -- local timeTips=GetTTFLabel(getlocal("activity_timeLabel") .. " :",G_getLS(20,16))
    -- timeTips:setAnchorPoint(ccp(0.5,0.5))
    -- timeTips:setPosition(ccp(G_SW / 2,G_SH - 165))
    -- timeTips:setColor(ccc3(204,255,255))
    -- self.bgLayer:addChild(timeTips,4)
    -- self.timeTips = timeTips

    -- local timeStr=activityVoApi:getActivityTimeStr(self.vo.st,self.vo.et)
    -- local timeLabel=GetTTFLabel(timeStr,G_getLS(20,16))
    -- timeLabel:setAnchorPoint(ccp(0.5,0.5))
    -- timeLabel:setPosition(ccp(G_SW / 2, G_SH - 185))
    -- self.bgLayer:addChild(timeLabel,4)
    -- self.timeLabel = timeLabel
    
    local tb = {childNum = 2,paramTb = {},anchorCcp = ccp(1, 0.5)}
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW - 15, G_SH-175), 5, "ac_qxzz_info_v".. self.vo.appear .. "_des",tb)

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
end

function acQxzzDialog:resetTab()
    local index=0
    for k,v in pairs(self.allTabs) do
        local  tabBtnItem=v
        if index==0 then
            tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+20,self.bgSize.height-tabBtnItem:getContentSize().height/2-75)
        else
            tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+24+tabBtnItem:getContentSize().width,self.bgSize.height-tabBtnItem:getContentSize().height/2-75)
        end
        if index==self.selectedTabIndex then
            tabBtnItem:setEnabled(false)
        end
        index=index+1
    end
    self.selectedTabIndex = 0
end

function acQxzzDialog:setMask()
  
end

function acQxzzDialog:refreshRedPoint()
    -- for key, value in pairs(self.allTabs) do
    --     local able = false
    --     if key == 2 then
    --         able = acMmpyVoApi:checkTaskReward()
    --     elseif key == 3 then
    --         able = acMmpyVoApi:hasRankR()
    --     end
    --     self:setNewIconTipVisibleByIdx(able,key)
    -- end
end

function acQxzzDialog:initTableView()
    if self.specialTabBtn then
        self.specialTabBtn:setTouchPriority(-(self.layerNum-1)*20-7)
    end
    if self.closeBtn then
        self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-7)
    end

    self.panelLineBg:setOpacity(0)
    self:tabClick(0)
end

function acQxzzDialog:tabClick(idx,isEffect)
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

function acQxzzDialog:hideTabAll()
    for i=1,3,1 do
        if self then
            if (self["layerTab"..i]~=nil) then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end
function acQxzzDialog:getDataByIdx(tabType)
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
        acQxzzVoApi:requestRankData(reqCallFunc)
    else
        reqCallFunc()
    end
end

function acQxzzDialog:switchTab(tabType, rankInfo)
    if tabType==nil then
        tabType=1
    end
    if self["acTab"..tabType]==nil then
        local tab
            if(tabType==1)then
                require "luascript/script/game/scene/gamedialog/activityAndNote/acQxzzTab1"
                tab=acQxzzTab1:new()
            elseif(tabType==2)then
                require "luascript/script/game/scene/gamedialog/activityAndNote/acQxzzTab2"
                tab=acQxzzTab2:new()
            end
        self["acTab"..tabType]=tab
        self["layerTab"..tabType]=tab:init(self.layerNum,self)
        self.bgLayer:addChild(self["layerTab"..tabType],1)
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
    self.timeTips2:setVisible(tabType == 2)
    self.timeLabel2:setVisible(tabType == 2)
    self.timeTips:setPositionY(tabType == 2 and G_SH-170 or G_SH-185)
    self.timeLabel:setPositionY(G_getPy(self.timeTips)+G_getH( self.timeTips)/2)
end

function acQxzzDialog:tick()
    local vo = acQxzzVoApi:getAcVo()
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
    end
end




