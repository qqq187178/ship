-- 银龙部队 排行榜界面
acFshhDialog=commonDialog:new()

function acFshhDialog:new(callBack)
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
    G_ap("public/acZshp/acZshp")            --船死亡获得的积分
    G_ap("boatImage/newUI2/newUI_tankFactoryEff", 1, true)
    G_ap("boatImage/newUI2/newUI_iconFlicker") -- 可领道具转圈光效
    G_ap("boatImage/newUI2/newUI_build")
    G_ap("public/acBbw/acBbwImages2021")
    G_ap("public/acJszlg/acJszlgEff")       --任务宝箱特效
    G_ap("public/acJszlg/acJszlgImages")
    G_ap("public/acYjqx/acYjqx")
    G_ap("public/acYjqx/acYjqx2")
    G_ap("public/acKndj/acKndj")
    G_ap("public/acFshh/acFshh")
    G_ap("public/acFshh/acFshhEffect")
    G_ap("public/acFshh/acFshhEffect2")
    G_ap("public/acFtyx/acFtyx1") --奖励预览
    G_ap("public/dockRefit/dockRefitImage2") --任务页签里的道具
    return nc
end

function acFshhDialog:dispose()
    G_rp("public/acZshp/acZshp")            --船死亡获得的积分
    G_rp("boatImage/newUI2/newUI_iconFlicker") -- 可领道具转圈光效
    G_rp("boatImage/newUI2/newUI_build")
    G_rp("public/acBbw/acBbwImages2021")
    G_rp("public/acJszlg/acJszlgEff")       --任务宝箱特效
    G_rp("public/acJszlg/acJszlgImages")
    G_rp("public/acYjqx/acYjqx")
    G_rp("public/acYjqx/acYjqx2")
    G_rp("public/acKndj/acKndj")
    G_rp("public/acFshh/acFshh")
    G_rp("public/acFshh/acFshhEffect")
    G_rp("public/acFshh/acFshhEffect2")
    G_rp("public/acFtyx/acFtyx1") --奖励预览
    G_rp("public/dockRefit/dockRefitImage2") --任务页签里的道具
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

function acFshhDialog:loadingData()
    local function realSwitchSubTab(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data.fshh then
            if sData.data.fshh then
                acFshhVoApi:updateData(sData.data.fshh)
            end
			self:resetTab()
            self:initTableView()
		end
	end
	socketHelper:fshh_get(realSwitchSubTab)
end

function acFshhDialog:initBg()
    self.vo =  acFshhVoApi:getAcVo()
    local str = "public/acFshh/ac_fshh_bg_v" .. self.vo.appear .. ".jpg"
    local xxBkg =CCSprite:create(str)
    xxBkg:setAnchorPoint(ccp(0,1))
    xxBkg:setPosition(0,G_SH- 79)
    self.bgLayer:addChild(xxBkg)
    self.bkg = xxBkg

    -- self.banner = G_addSp(self.bgLayer, ccp(0,G_SH - 75 - 256), "ac_yjqx_banner.png", {childNum = 0,anchorCcp=ccp(0,0)})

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
    local rankLimit = acFshhVoApi:getAcCfg("rankLimit")
    local tb = {paramTb = {[6] = {rankLimit}},anchorCcp = ccp(1, 0.5)}
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW - 15, G_SH-175), 7, "ac_fshh_info_v".. self.vo.textVer .. "_des",tb)

end

function acFshhDialog:resetTab()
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

function acFshhDialog:refreshRedPoint()
    for key, value in pairs(self.allTabs) do
        local able = false
        if key == 1 then
            able = acFshhVoApi:isGetChargeReward()
        elseif key == 3 then
            able = acFshhVoApi:getTaskRedPoint() or acFshhVoApi:boxCanReward()
        end
        self:setNewIconTipVisibleByIdx(able,key)
    end
end
function acFshhDialog:initTableView()
    if self.specialTabBtn then
        self.specialTabBtn:setTouchPriority(-(self.layerNum-1)*20-7)
    end
    if self.closeBtn then
        self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-7)
    end

    self.panelLineBg:setOpacity(0)
    self:tabClick(0)
end

function acFshhDialog:tabClick(idx,isEffect)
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

function acFshhDialog:hideTabAll()
    for i=1,3,1 do
        if self then
            if (self["layerTab"..i]~=nil) then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end
function acFshhDialog:getDataByIdx(tabType)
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
        acFshhVoApi:requestRankData(reqCallFunc)
    else
        reqCallFunc()
    end
end

function acFshhDialog:switchTab(tabType, rankInfo)
    if tabType==nil then
        tabType=1
    end
    if self["acTab"..tabType]==nil then
        local tab
            if(tabType==1)then
                tab=acFshhTab1:new()
            elseif(tabType==2)then
                tab=acFshhTab2:new()
            elseif(tabType==3)then
                tab=acFshhTab3:new()            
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
    local timeStr
    if tabType == 1 then
        timeStr=activityVoApi:getActivityTimeStr(self.vo.st,self.vo.et - 86400)
    else
        timeStr=activityVoApi:getActivityTimeStr(self.vo.st,self.vo.et)
    end
    self.timeLabel:setString(timeStr)
end

function acFshhDialog:tick()
    local vo = acFshhVoApi:getAcVo()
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

-- function acFshhDialog:update()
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

function acFshhDialog:refreshIconTipVisible()

end


