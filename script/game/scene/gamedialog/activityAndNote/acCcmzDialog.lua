acCcmzDialog=commonDialog:new()

function acCcmzDialog:new(callBack)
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
    G_ap("public/acCcmz/acCcmz") 
    G_ap("public/acflzb",1)
 
    G_ap("public/acBzld/acBzld")
    -- G_ap("public/acKsdb/acksdbEffect")  
    return nc
end

function acCcmzDialog:loadingData()
    local function realSwitchSubTab(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data.ccmz then
            if sData.data.ccmz then
                acCcmzVoApi:updateData(sData.data.ccmz)
            end
            self:resetTab()
            self:initTableView()
		end
	end
	socketHelper:ccmz_get(realSwitchSubTab)
end

function acCcmzDialog:dispose()
    G_rp("public/acCcmz/acCcmz") 
    G_rp("public/acflzb",1)  
    G_rp("public/acBzld/acBzld")
    -- G_rp("public/acKsdb/acksdbEffect")  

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

function acCcmzDialog:initBg()
   
  
end

function acCcmzDialog:resetTab()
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

function acCcmzDialog:setMask()
  
end

function acCcmzDialog:refreshRedPoint()
    for key, value in pairs(self.allTabs) do
        local able = false
        if key == 2 then
            able = acCcmzVoApi:checkTaskReward()
        end
        self:setNewIconTipVisibleByIdx(able,key)
    end
end

function acCcmzDialog:initTableView()
    if self.specialTabBtn then
        self.specialTabBtn:setTouchPriority(-(self.layerNum-1)*20-7)
    end
    if self.closeBtn then
        self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-7)
    end

    self.vo = acCcmzVoApi:getAcVo()

    -- self.banner = G_addSp(self.bgLayer,ccp(G_SW/2,G_SH-145),"ac_ksdb_banner.png",{scale=1,anchorCcp=ccp(0.5,1)})

    local timeTips=GetTTFLabel(getlocal("activity_timeLabel") .. " :",G_getLS(20,16))
    timeTips:setAnchorPoint(ccp(0.5,0.5))
    timeTips:setPosition(ccp(G_SW / 2,G_SH - 165))
    timeTips:setColor(ccc3(204,255,255))
    self.bgLayer:addChild(timeTips,4)
    self.timeTips = timeTips

    local timeStr=activityVoApi:getActivityTimeStr(self.vo.st,self.vo.et)
    local timeLabel=GetTTFLabel(timeStr,G_getLS(20,16))
    timeLabel:setAnchorPoint(ccp(0.5,0.5))
    timeLabel:setPosition(ccp(G_SW / 2, G_SH - 185))
    -- timeLabel:setColor(ccc3(225,129,20))
    self.bgLayer:addChild(timeLabel,4)
    self.timeLabel = timeLabel
    
    local tb = {touchNum = 6,childNum = 2,paramTb = {},anchorCcp = ccp(1, 0.5)}
    G_addInfoBtn(self.bgLayer, self.layerNum + 1, ccp(G_SW - 15, G_SH-175), 5, "ac_ccmz_info_v".. self.vo.appear .. "_des",tb)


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

    self.panelLineBg:setOpacity(0)
    self:tabClick(0)
end

function acCcmzDialog:tabClick(idx,isEffect)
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
                local tabBtnLabel=tolua.cast(v:getChildByTag(31),"CCLabelTTF")
                tabBtnLabel:setColor(G_tabTitleColorSelected)
            else
                v:setEnabled(true)
                local tabBtnLabel=tolua.cast(v:getChildByTag(31),"CCLabelTTF")
                tabBtnLabel:setColor(G_tabTitleColorUnselected)
            end
        end
    end

    callBack()
end

function acCcmzDialog:hideTabAll()
    for i=1,3,1 do
        if self then
            if (self["layerTab"..i]~=nil) then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end
function acCcmzDialog:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType==nil then
        tabType=1
    end

    local function reqCallFunc(rankInfo)
        local data = rankInfo or {}
        self:switchTab(tabType, data)
        self:refreshRedPoint()
    end
    -- if tabType == 3 then
    --     -- acMmpyVoApi:requestRankData(reqCallFunc)
    -- else
        reqCallFunc()
    -- end
end

function acCcmzDialog:switchTab(tabType, rankInfo)
    if tabType==nil then
        tabType=1
    end
    if self["acTab"..tabType]==nil then
        local tab
            if(tabType==1)then
                require "luascript/script/game/scene/gamedialog/activityAndNote/acCcmzTab1"
                tab=acCcmzTab1:new()
            elseif(tabType==2)then
                require "luascript/script/game/scene/gamedialog/activityAndNote/acCcmzTab2"
                tab=acCcmzTab2:new()
            elseif(tabType==3)then
                require "luascript/script/game/scene/gamedialog/activityAndNote/acCcmzTab3"
                tab=acCcmzTab3:new()            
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
    self:setMask()
    -- self.banner:setVisible(tabType==2)
end

function acCcmzDialog:tick()
    local vo = acCcmzVoApi:getAcVo()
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
