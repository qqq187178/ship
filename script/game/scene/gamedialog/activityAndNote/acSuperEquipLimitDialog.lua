acSuperEquipLimitDialog=commonDialog:new()

function acSuperEquipLimitDialog:new()
    local nc={
        layerTab1=nil,
        layerTab2=nil,

        limitTab1=nil,
        limitTab2=nil,

        isEnd=false,

        descLb=nil,
    }
    setmetatable(nc,self)
    self.__index=self

    G_ap("public/acSuperEquipLimit_6/acSuperEquipLimit_6")
   
    return nc
end

function acSuperEquipLimitDialog:doUserHandler()

    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end
    local bg = "public/acSuperEquipLimit_6/acSuperEquipLimit_bkg.jpg"
    if acSuperEquipLimitVoApi:getVersion() == 8 then
        bg = "public/acSuperEquipLimit_6/acSuperEquipLimit_v8_bkg.jpg"
    end
    local banner = "acSuperEquipLimit_banner.png"
    if acSuperEquipLimitVoApi:getVersion() == 8 then
        banner = "acSuperEquipLimit_banner_v8.png"
    end
    
    G_addSp(self.bgLayer, ccp(G_SW/2,0), "acSuperEquipLimit_bottom.png", {anchorCcp=ccp(0.5,0),childNum=0})
    self.bkg = G_addSp_noPlist(self.bgLayer,  bg, ccp(G_SW/2,G_SH-80), {anchorCcp=ccp(0.5,1),childNum=0})
    G_addSp(self.bgLayer, ccp(G_SW/2,G_SH-150), banner, {anchorCcp=ccp(0.5,1),childNum=0})
    -- self:showActivityBg(175)
    self:initShenHe()
end

function acSuperEquipLimitDialog:resetTab()
    local index=0
    for k,v in pairs(self.allTabs) do
         local  tabBtnItem=v
         if index==0 then
          tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+20,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
         elseif index==1 then
          tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+24+tabBtnItem:getContentSize().width,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
         end
         if index==self.selectedTabIndex then
             tabBtnItem:setEnabled(false)
         end 
         index=index+1
    end
    self.selectedTabIndex = 0
end

function acSuperEquipLimitDialog:resetForbidLayer()
    if self and self.selectedTabIndex and self.topforbidSp and self.bottomforbidSp then
        if (self.selectedTabIndex==1) then
            self.topforbidSp:setPosition(ccp(0,self.bgLayer:getContentSize().height-175+70))
            self.topforbidSp:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width, 175+70))
            self.bottomforbidSp:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width, 165))
        elseif (self.selectedTabIndex==0) then
            self.topforbidSp:setContentSize(CCSizeMake(0, 0))
            self.bottomforbidSp:setContentSize(CCSizeMake(0, 0))
        end
    end
end

function acSuperEquipLimitDialog:initTableView()
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    local function callBack(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-10,self.bgLayer:getContentSize().height-85-120),nil)
    self.tv:setPosition(ccp(30,165))

    local function nilFunction()
    end
    -- local lineBg=LuaCCScale9Sprite:createWithSpriteFrameName("panelLineBg.png",CCRect(168, 86, 10, 10),nilFunction)
    -- lineBg:setPosition(ccp(G_VisibleSizeWidth/2,self.bgLayer:getContentSize().height/2-66))
    -- lineBg:setContentSize(CCSizeMake(600,G_VisibleSizeHeight-180))
    -- self.bgLayer:addChild(lineBg)

    local function initInfo()
        local function bgClick()
        end
        local h=G_VisibleSizeHeight-160
        local w=G_VisibleSizeWidth-50 --背景框的宽度
        local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("hengBkg.png",CCRect(60,24,8,2),bgClick)
        backSprie:setContentSize(CCSizeMake(w,150))
        backSprie:setAnchorPoint(ccp(0.5,1))
        backSprie:setPosition(ccp(G_VisibleSizeWidth/2,h))
        backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
        backSprie:setIsSallow(true)
        backSprie:setOpacity(0)
        self.bgLayer:addChild(backSprie)

        local function touch(tag,object)
            PlayEffect(audioCfg.mouseClick)
            --显示活动信息
            self:showInfor()
        end

        local menuItemDesc=GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",touch,nil,nil,0)
        menuItemDesc:setAnchorPoint(ccp(1,1))
        -- menuItemDesc:setScale(0.8)
        local menuDesc=CCMenu:createWithItem(menuItemDesc)
        menuDesc:setTouchPriority(-(self.layerNum-1)*20-3)
        menuDesc:setPosition(ccp(w-10,backSprie:getContentSize().height))
        backSprie:addChild(menuDesc)

        local timeSize = 25
        local sx=90
        if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
            timeSize =20
            sx=30
        end
        local descStr1=acSuperEquipLimitVoApi:getTimeStr()
        local timeTitle = GetTTFLabel(getlocal("activity_timeLabel"),timeSize)
        timeTitle:setAnchorPoint(ccp(0,1))
        timeTitle:setPosition(ccp(sx, 125))
        backSprie:addChild(timeTitle)
        timeTitle:setColor(G_ColorGreen)

        local timeLabel = GetTTFLabel(descStr1,timeSize)
        timeLabel:setAnchorPoint(ccp(0,1))
        timeLabel:setPosition(ccp(sx+timeTitle:getContentSize().width+10,125))
        backSprie:addChild(timeLabel)

        local descStr=getlocal("superEquipLimit_tab2_desc_tab1")
        local desTv,desLabel=G_LabelTableView(CCSizeMake(w-30,70),descStr,22,kCCTextAlignmentLeft)
        backSprie:addChild(desTv)
        desTv:setPosition(ccp(15,15))
        desTv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
        desTv:setMaxDisToBottomOrTop(120)
        self.descLb=desLabel

        self:refreshInfo()
    end
    initInfo()
    self:tabClick(0)
end

function acSuperEquipLimitDialog:showInfor()
    -- if self.selectedTabIndex==0 then
    -- local tabStr={}
    local tabColor={}
    local tabAlignment={}
    
    tabColor={nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,G_ColorYellowPro}
    tabAlignment={nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,kCCTextAlignmentCenter}
    local td=smallDialog:new()
    local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,self.tabStr,25,tabColor,nil,nil,true)
    sceneGame:addChild(dialog,self.layerNum+1)
    -- end
end

function acSuperEquipLimitDialog:refreshInfo()
    if self.descLb then
        local descStr=getlocal("superEquipLimit_tab2_desc_tab"..(self.selectedTabIndex+1))
        self.descLb:setString(descStr)
    end
end

function acSuperEquipLimitDialog:tabClick(idx,isEffect)
    -- if idx == 0 then
    --     self.bkg:setVisible(true)
    -- elseif idx == 1 then
    --     self.bkg:setVisible(false)
    -- end
    if isEffect==false then
    else
        PlayEffect(audioCfg.mouseClick)
    end
    local function realSwitchSubTab(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.limitsequip then
            acSuperEquipLimitVoApi:updata(sData.data.limitsequip)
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
    end
    socketHelper:limitsequip(0,1,1,realSwitchSubTab)
end

function acSuperEquipLimitDialog:goTaskDialog()
    self.oldSelectedTabIndex=self.selectedTabIndex
    self:tabClickColor(1)
    self:tabClick(1,false)
end

function acSuperEquipLimitDialog:hideTabAll()
    for i=1,2 do
        if self then
            if (self["layerTab"..i]~=nil) then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end
function acSuperEquipLimitDialog:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType==nil then
        tabType=1
    end
    self:switchTab(tabType)
end

function acSuperEquipLimitDialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end
   	if self["limitTab"..tabType]==nil then
   		local tab
   		if(tabType==1)then
	   		tab=acSuperEquipLimitTab1:new()
	   	elseif(tabType==2)then
	   		tab=acSuperEquipLimitTab2:new()
	   	end
	   	self["limitTab"..tabType]=tab
	   	self["layerTab"..tabType]=tab:init(self.layerNum,self)
	   	self.bgLayer:addChild(self["layerTab"..tabType],10)
   	end
    for i=1,2 do
    	if(i==tabType)then
    		if(self["layerTab"..i]~=nil)then
    			self["layerTab"..i]:setPosition(ccp(0,0))
    			self["layerTab"..i]:setVisible(true)
                if self["limitTab"..tabType].updateUI then
                    self["limitTab"..tabType]:updateUI()
                end
    		end
    	else
    		if(self["layerTab"..i]~=nil)then
    			self["layerTab"..i]:setPosition(ccp(999333,0))
    			self["layerTab"..i]:setVisible(false)
    		end
    	end
    end
    self:refreshInfo()
end

function acSuperEquipLimitDialog:tick()
    if acSuperEquipLimitVoApi:isEnd()==true then
        self:close()
        do return end
    end
    if self and self.bgLayer then
        for i=1,2 do
            if self["limitTab"..i]~=nil and self["limitTab"..i].tick then
                self["limitTab"..i]:tick()
            end
        end
    end

    if self.isEnd~=acSuperEquipLimitVoApi:acIsStop() then
        self.isEnd=acSuperEquipLimitVoApi:acIsStop()
    end
end

function acSuperEquipLimitDialog:initShenHe()
    if base.harmonyversion==1 then
        local rewardData = G_getShenHeAward(acSuperEquipLimitVoApi.name)
        local reward = FormatItem(rewardData)[1]
        self.tabStr={"\n",getlocal("sh_superEquipLimit_tab1_info5"),"\n",getlocal("sh_superEquipLimit_tab1_info4"),"\n",getlocal("sh_superEquipLimit_tab1_info3",{reward.name}),"\n",getlocal("sh_superEquipLimit_tab1_info2"),"\n",getlocal("sh_superEquipLimit_tab1_info1",{reward.name}),"\n"}
    else
        self.tabStr={"\n",getlocal("superEquipLimit_tab1_info3"),"\n",getlocal("superEquipLimit_tab1_info2"),"\n",getlocal("superEquipLimit_tab1_info1"),"\n",getlocal("activityDescription"),"\n"}
    end
end

function acSuperEquipLimitDialog:refreshIconTipVisible()
end

function acSuperEquipLimitDialog:fastTick()
    if self.limitTab1 then
        self.limitTab1:fastTick()
    end
end

function acSuperEquipLimitDialog:dispose()
    if self.limitTab1 then
        self.limitTab1:dispose()
    end
    if self.limitTab2 then
        self.limitTab2:dispose()
    end

    self.layerTab1=nil
    self.layerTab2=nil
    self.layerTab3=nil
    
    self.limitTab1=nil
    self.limitTab2=nil

    self.isEnd=false
    self.descLb=nil

    G_rp("public/acSuperEquipLimit_6/acSuperEquipLimit_6")
end
