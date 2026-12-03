acNationalDayDialog=commonDialog:new()

function acNationalDayDialog:new()
    local nc={
        layerTab1=nil,
        layerTab2=nil,
        layerTab3=nil,

        nationTab1=nil,
        nationTab2=nil,
        nationTab3=nil,

        isEnd=false,

        descLb=nil,
    }
    setmetatable(nc,self)
    self.__index=self
   
    return nc
end

function acNationalDayDialog:doUserHandler()
    self:showActivityBg(175)
end

function acNationalDayDialog:resetTab()
    local index=0
    for k,v in pairs(self.allTabs) do
         local  tabBtnItem=v

         if index==0 then
         tabBtnItem:setPosition(119,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
         elseif index==1 then
         tabBtnItem:setPosition(320,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)

         elseif index==2 then
         tabBtnItem:setPosition(521,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
         end
         if index==self.selectedTabIndex then
             tabBtnItem:setEnabled(false)
         end
         index=index+1
    end
    self.isEnd=acNationalDayVoApi:acIsStop()
end

function acNationalDayDialog:resetForbidLayer()
    if self and self.selectedTabIndex and self.topforbidSp and self.bottomforbidSp then
        if (self.selectedTabIndex==1) then
            self.topforbidSp:setPosition(ccp(0,self.bgLayer:getContentSize().height-175+70))
            self.topforbidSp:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width, 175+70))
            self.bottomforbidSp:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width, 165))
        elseif (self.selectedTabIndex==0) then
            self.topforbidSp:setContentSize(CCSizeMake(0, 0))
            self.bottomforbidSp:setContentSize(CCSizeMake(0, 0))
        elseif (self.selectedTabIndex==2) then
            self.topforbidSp:setPosition(ccp(0,self.bgLayer:getContentSize().height-210))
            self.topforbidSp:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width, 210))
            self.bottomforbidSp:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width, 130))
        end
    end
end

function acNationalDayDialog:initTableView()
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    local function callBack(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-10,self.bgLayer:getContentSize().height-85-120),nil)
    self.tv:setPosition(ccp(30,165))

    local function nilFunction()
    end
    local lineBg=LuaCCScale9Sprite:createWithSpriteFrameName("panelLineBg.png",CCRect(168, 86, 10, 10),nilFunction)
    lineBg:setPosition(ccp(G_VisibleSizeWidth/2,self.bgLayer:getContentSize().height/2-66))
    lineBg:setContentSize(CCSizeMake(600,G_VisibleSizeHeight-180))
    self.bgLayer:addChild(lineBg)

    local function initInfo()
        local function bgClick()
        end
        local h=G_VisibleSizeHeight-160
        local w=G_VisibleSizeWidth-50 --背景框的宽度
        local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("CorpsLevel.png",CCRect(60,24,8,2),bgClick)
        backSprie:setContentSize(CCSizeMake(w,150))
        backSprie:setAnchorPoint(ccp(0.5,1))
        backSprie:setPosition(ccp(G_VisibleSizeWidth/2,h))
        backSprie:setTouchPriority(-(self.layerNum-1)*20-6)
        backSprie:setIsSallow(true)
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
        menuDesc:setTouchPriority(-(self.layerNum-1)*20-7)
        menuDesc:setPosition(ccp(w-10,backSprie:getContentSize().height-5))
        backSprie:addChild(menuDesc)

        local timeSize = 25
        local sx=90
        if G_getCurChoseLanguage()=="ru" or G_getCurChoseLanguage()=="de" or G_getCurChoseLanguage()=="en" or G_getCurChoseLanguage()=="in" or G_getCurChoseLanguage() =="fr" then
            timeSize =20
            sx=30
        end
        local descStr1=acNationalDayVoApi:getTimeStr()
        local timeTitle = GetTTFLabel(getlocal("activity_timeLabel"),timeSize)
        timeTitle:setAnchorPoint(ccp(0,1))
        timeTitle:setPosition(ccp(sx, 125))
        backSprie:addChild(timeTitle)
        timeTitle:setColor(G_ColorGreen)

        local timeLabel = GetTTFLabel(descStr1,timeSize)
        timeLabel:setAnchorPoint(ccp(0,1))
        timeLabel:setPosition(ccp(sx+timeTitle:getContentSize().width+10,125))
        backSprie:addChild(timeLabel)

        local desTv,desLabel=G_LabelTableView(CCSizeMake(w-30,70),getlocal("activity_nationalDay_tab1_desc"),25,kCCTextAlignmentLeft)
        backSprie:addChild(desTv)
        desTv:setPosition(ccp(15,15))
        desTv:setTableViewTouchPriority(-(self.layerNum-1)*20-7)
        desTv:setMaxDisToBottomOrTop(100)
        self.descLb=desLabel

        self:refreshInfo()
    end
    initInfo()
    self:tabClick(0)
end

function acNationalDayDialog:showInfor()
    if self.selectedTabIndex==0 then
        local tabStr={}
        local tabColor={}
        local tabAlignment={}
        local refreshNum = acNationalDayVoApi:getReNum()
        tabStr={"\n",getlocal("activity_nationalDay_tab1_info5"),"\n",getlocal("activity_nationalDay_tab1_info4"),"\n",getlocal("activity_nationalDay_tab1_info3"),"\n",getlocal("activity_nationalDay_tab1_info2",{refreshNum}),"\n",getlocal("activity_nationalDay_tab1_info1"),"\n",getlocal("activityDescription"),"\n"}
        tabColor={nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,G_ColorYellowPro}
        tabAlignment={nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,kCCTextAlignmentCenter}
        local td=smallDialog:new()
        local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,tabColor,nil,nil,nil,tabAlignment)
        sceneGame:addChild(dialog,self.layerNum+1)
    elseif self.selectedTabIndex==1 then
        local tabStr={}
        local tabColor={}
        local tabAlignment={}
        tabStr={"\n",getlocal("activity_nationalDay_tab2_info3"),"\n",getlocal("activity_nationalDay_tab2_info2"),"\n",getlocal("activity_nationalDay_tab2_info1"),"\n",getlocal("activityDescription"),"\n"}
        tabColor={nil,nil,nil,nil,nil,nil,nil,G_ColorYellowPro}
        tabAlignment={nil,nil,nil,nil,nil,nil,nil,kCCTextAlignmentCenter}
        local td=smallDialog:new()
        local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,tabColor,nil,nil,nil,tabAlignment)
        sceneGame:addChild(dialog,self.layerNum+1)
    elseif self.selectedTabIndex==2 then
        local tabStr={}
        local tabColor={}
        local tabAlignment={}
        tabStr={"\n",getlocal("activity_nationalDay_tab3_info2"),"\n",getlocal("activity_nationalDay_tab3_info1"),"\n",getlocal("activityDescription"),"\n"}
        tabColor={nil,nil,nil,nil,nil,G_ColorYellowPro}
        tabAlignment={nil,nil,nil,nil,nil,kCCTextAlignmentCenter}
        local td=smallDialog:new()
        local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,tabColor,nil,nil,nil,tabAlignment)
        sceneGame:addChild(dialog,self.layerNum+1)
    end
end

function acNationalDayDialog:refreshInfo()
    if self.descLb then
        local descStr=getlocal("activity_nationalDay_tab"..(self.selectedTabIndex+1).."_desc")
        self.descLb:setString(descStr)
    end
end

function acNationalDayDialog:tabClick(idx,isEffect)
    if isEffect==false then
    else
        PlayEffect(audioCfg.mouseClick)
    end
    local function realSwitchSubTab(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.nationalDay then
            acNationalDayVoApi:updata(sData.data.nationalDay)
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
    if idx==0 or idx==2 then
        socketHelper:nationDayRequest(0,1,1,realSwitchSubTab)
    else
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

function acNationalDayDialog:goTaskDialog()
    self.oldSelectedTabIndex=self.selectedTabIndex
    self:tabClickColor(1)
    self:tabClick(1,false)
end

function acNationalDayDialog:hideTabAll()
    for i=1,3 do
        if self then
            if (self["layerTab"..i]~=nil) then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end
function acNationalDayDialog:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType==nil then
        tabType=1
    end
    self:switchTab(tabType)
end

function acNationalDayDialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end
   	if self["nationTab"..tabType]==nil then
   		local tab
   		if(tabType==1)then
	   		tab=acNationalDayTab1:new()
	   	elseif(tabType==2)then
	   		tab=acNationalDayTab2:new()
	   	else
	   		tab=acNationalDayTab3:new()
	   	end
	   	self["nationTab"..tabType]=tab
	   	self["layerTab"..tabType]=tab:init(self.layerNum,self)
	   	self.bgLayer:addChild(self["layerTab"..tabType],10)
   	end
    for i=1,3 do
    	if(i==tabType)then
    		if(self["layerTab"..i]~=nil)then
    			self["layerTab"..i]:setPosition(ccp(0,0))
    			self["layerTab"..i]:setVisible(true)
                if self["nationTab"..tabType].updateUI then
                    self["nationTab"..tabType]:updateUI()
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

function acNationalDayDialog:tick()
    if acNationalDayVoApi:isEnd()==true then
        self:close()
        do return end
    end
    if self and self.bgLayer then
        for i=1,3 do
            if self["nationTab"..i]~=nil and self["nationTab"..i].tick then
                self["nationTab"..i]:tick()
            end
        end
    end

    if self.isEnd~=acNationalDayVoApi:acIsStop() then
        self.isEnd=acNationalDayVoApi:acIsStop()
    end
end

function acNationalDayDialog:refreshIconTipVisible()
end

function acNationalDayDialog:fastTick()
    if self.nationTab1 then
        self.nationTab1:fastTick()
    end
end

function acNationalDayDialog:dispose()
    if self.nationTab1 then
        self.nationTab1:dispose()
    end
    if self.nationTab2 then
        self.nationTab2:dispose()
    end
    if self.nationTab3 then
        self.nationTab3:dispose()
    end

    self.layerTab1=nil
    self.layerTab2=nil
    self.layerTab3=nil
    
    self.nationTab1=nil
    self.nationTab2=nil
    self.nationTab3=nil

    self.isEnd=false
    self.descLb=nil
end
