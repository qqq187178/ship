require "luascript/script/game/scene/gamedialog/activityAndNote/acMidAutumnTask"
require "luascript/script/game/scene/gamedialog/activityAndNote/acMidAutumnLottery"
require "luascript/script/game/scene/gamedialog/activityAndNote/acMidAutumnRank"
acMidAutumnDialog=commonDialog:new()

function acMidAutumnDialog:new()
    local nc={
        layerTab1=nil,
        layerTab2=nil,

        midAutumnTab1=nil,
        midAutumnTab2=nil,

        isEnd=false,

        descLb=nil,
    }
    setmetatable(nc,self)
    self.__index=self
   
    G_ap("public/acMidAutumn/acMidAutumnImage")
    return nc
end

function acMidAutumnDialog:doUserHandler()
    -- self:showActivityBg(175)
end

function acMidAutumnDialog:resetTab()
    local index=0
    for k,v in pairs(self.allTabs) do
         local  tabBtnItem=v
        tabBtnItem:setAnchorPoint(ccp(k%2,0.5))
         if index==0 then
         tabBtnItem:setPosition(G_SW/2-2,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
         elseif index==1 then
         tabBtnItem:setPosition(G_SW/2+2,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
         end
         if index==self.selectedTabIndex then
             tabBtnItem:setEnabled(false)
         end
         index=index+1
    end
    self.isEnd=acMidAutumnVoApi:acIsStop()
    local tasklist=acMidAutumnVoApi:getChangedTaskList()
    local taskCount=SizeOfTable(tasklist)
    local isFree=acMidAutumnVoApi:isFreeRefresh()   
    if taskCount==0 and isFree==true then
        local function callback()
            self:tabClick(0,false)
        end
        acMidAutumnVoApi:midAutumnRequest(1,0,callback)
    else
        self:tabClick(0,false)
    end

    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end
end

function acMidAutumnDialog:resetForbidLayer()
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

function acMidAutumnDialog:initTableView()
    -- self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    -- local function callBack(...)
    -- end
    -- local hd= LuaEventHandler:createHandler(callBack)
    -- self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-10,self.bgLayer:getContentSize().height-85-120),nil)
    -- self.tv:setPosition(ccp(30,165))

    -- local function nilFunction()
    -- end
    -- local lineBg=LuaCCScale9Sprite:createWithSpriteFrameName("panelLineBg.png",CCRect(168, 86, 10, 10),nilFunction)
    -- lineBg:setPosition(ccp(G_VisibleSizeWidth/2,self.bgLayer:getContentSize().height/2-66))
    -- lineBg:setContentSize(CCSizeMake(600,G_VisibleSizeHeight-180))
    -- self.bgLayer:addChild(lineBg)

    -- local function initInfo()
    --     local function bgClick()
    --     end
    --     local h=G_VisibleSizeHeight-160
    --     local w=G_VisibleSizeWidth-50 --背景框的宽度
    --     local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("CorpsLevel.png",CCRect(60,24,8,2),bgClick)
    --     backSprie:setContentSize(CCSizeMake(w,150))
    --     backSprie:setAnchorPoint(ccp(0.5,1))
    --     backSprie:setPosition(ccp(G_VisibleSizeWidth/2,h))
    --     backSprie:setTouchPriority(-(self.layerNum-1)*20-4)
    --     backSprie:setIsSallow(true)
    --     self.bgLayer:addChild(backSprie)

    --     local function touch(tag,object)
    --         PlayEffect(audioCfg.mouseClick)
    --         --显示活动信息
    --         self:showInfor()
    --     end

    --     local menuItemDesc=GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",touch,nil,nil,0)
    --     menuItemDesc:setAnchorPoint(ccp(1,1))
    --     -- menuItemDesc:setScale(0.8)
    --     local menuDesc=CCMenu:createWithItem(menuItemDesc)
    --     menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    --     menuDesc:setPosition(ccp(w-10,backSprie:getContentSize().height-5))
    --     backSprie:addChild(menuDesc)

    --     local timeSize = 23
    --     local sx=90
    --     if G_getCurChoseLanguage()=="de" or G_getCurChoseLanguage()=="en" or G_getCurChoseLanguage()=="in" or G_getCurChoseLanguage() =="fr" then
    --         timeSize =20
    --     elseif G_getCurChoseLanguage()=="ru" then
    --         timeSize =18
    --         sx=30
    --     end
    --     local descStr1=acMidAutumnVoApi:getTimeStr()
    --     local descStr2=acMidAutumnVoApi:getRewardTimeStr()

    --     local timeTitle = GetTTFLabel(getlocal("activity_timeLabel"),timeSize)
    --     timeTitle:setAnchorPoint(ccp(0,1))
    --     timeTitle:setPosition(ccp(sx, 140))
    --     backSprie:addChild(timeTitle)
    --     timeTitle:setColor(G_ColorGreen)

    --     local timeLabel = GetTTFLabel(descStr1,timeSize)
    --     timeLabel:setAnchorPoint(ccp(0,1))
    --     timeLabel:setPosition(ccp(sx+timeTitle:getContentSize().width+10,140))
    --     backSprie:addChild(timeLabel)

    --     local rewardTimeTitle = GetTTFLabel(getlocal("recRewardTime"),timeSize)
    --     rewardTimeTitle:setAnchorPoint(ccp(0,1))
    --     rewardTimeTitle:setPosition(ccp(sx, 110))
    --     backSprie:addChild(rewardTimeTitle)
    --     rewardTimeTitle:setColor(G_ColorYellowPro)

    --     local rechargeTimeLabel = GetTTFLabel(descStr2,timeSize)
    --     rechargeTimeLabel:setAnchorPoint(ccp(0,1))
    --     rechargeTimeLabel:setPosition(ccp(sx+rewardTimeTitle:getContentSize().width+10,110))
    --     backSprie:addChild(rechargeTimeLabel)

    --     local desTv,desLabel=G_LabelTableView(CCSizeMake(w-30,70),getlocal("activity_midautumn_desc1"),25,kCCTextAlignmentLeft)
    --     backSprie:addChild(desTv)
    --     desTv:setPosition(ccp(15,10))
    --     desTv:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    --     desTv:setMaxDisToBottomOrTop(100)
    --     self.descLb=desLabel

    --     self:refreshInfo()
    -- end
    -- initInfo()
end

function acMidAutumnDialog:showInfor()
    if self.selectedTabIndex==0 then
        local tabStr={}
        local tabColor={}
        local tabAlignment={}
        tabStr={"\n",getlocal("midautumn_lottery_rule3"),"\n",getlocal("midautumn_lottery_rule2"),"\n",getlocal("midautumn_lottery_rule1"),"\n",getlocal("activityDescription"),"\n"}
        tabColor={nil,nil,nil,nil,nil,nil,nil,G_ColorYellowPro}
        tabAlignment={nil,nil,nil,nil,nil,nil,nil,kCCTextAlignmentCenter}
        local td=smallDialog:new()
        local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,tabColor,nil,nil,nil,tabAlignment)
        sceneGame:addChild(dialog,self.layerNum+1)
    elseif self.selectedTabIndex==1 then
        local tabStr={}
        local tabColor={}
        local tabAlignment={}
        local rewards=acMidAutumnVoApi:getRebelReward()
        local rewardCount=SizeOfTable(rewards)
        local str=""
        for k,v in pairs(rewards) do
            if k==rewardCount then
                str=str..v.name
            else
                str=str..v.name..","
            end
        end
        tabStr={"\n",getlocal("midautumn_task_rule4"),"\n",getlocal("midautumn_task_rule3"),"\n",getlocal("midautumn_task_rule2"),"\n",getlocal("midautumn_task_rule1"),"\n",getlocal("activityDescription"),"\n"}
        tabColor={nil,nil,nil,nil,nil,nil,nil,nil,nil,G_ColorYellowPro}
        tabAlignment={nil,nil,nil,nil,nil,nil,nil,nil,nil,kCCTextAlignmentCenter}
        local td=smallDialog:new()
        local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,tabColor,nil,nil,nil,tabAlignment)
        sceneGame:addChild(dialog,self.layerNum+1)
    elseif self.selectedTabIndex==2 then
        local strTab={}
        local colorTab={}
        local tabAlignment={}
        local rewards=acMidAutumnVoApi:getRankReward()
        local needRank=0
        for k,v in pairs(rewards) do
            local rank=v[1]
            local reward=FormatItem(v[2],false,true)
            local rewardCount=SizeOfTable(reward)
            local str=""
            for k,v in pairs(reward) do
                if k==rewardCount then
                    str=str..v.name.." x"..v.num
                else
                    str=str..v.name.." x"..v.num..","
                end
            end
            if rank[1]==rank[2] then
                str=getlocal("rank_reward_str",{rank[1],str})
            else
                str=getlocal("rank_reward_str",{rank[1].."~"..rank[2],str})
            end
            table.insert(strTab,1,str)
            table.insert(colorTab,1,G_ColorWhite)
            table.insert(tabAlignment,1,kCCTextAlignmentLeft)
            if tonumber(rank[2])>needRank then
                needRank=rank[2]
            end
        end
        table.insert(strTab,1," ")
        table.insert(colorTab,1,G_ColorWhite)
        table.insert(tabAlignment,1,kCCTextAlignmentLeft)
        local ruleStr=getlocal("activityDescription")
        local ruleStr1=getlocal("miaautumn_rank_rule1",{acMidAutumnVoApi:getRankLimit()})
        local ruleStr2=getlocal("miaautumn_rank_rule2")
        local ruleStr3=getlocal("miaautumn_rank_rule3",{needRank})
        local ruleStr4=getlocal("miaautumn_rank_rule4")

        local strTab2={" ",ruleStr4," ",ruleStr3,ruleStr2,ruleStr1," ",ruleStr," "}
        for k,v in pairs(strTab2) do
            table.insert(strTab,v)
            if tostring(v)==tostring(ruleStr) or tostring(v)==tostring(ruleStr4) then
                table.insert(colorTab,G_ColorYellowPro)
                table.insert(tabAlignment,kCCTextAlignmentCenter)
            else
                table.insert(colorTab,G_ColorWhite)
                table.insert(tabAlignment,kCCTextAlignmentLeft)
            end     
        end
        local td=smallDialog:new()
        local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,strTab,25,colorTab,nil,nil,nil,tabAlignment)
        sceneGame:addChild(dialog,self.layerNum+1)
    end
end

function acMidAutumnDialog:refreshInfo()
    -- if self.descLb then
    --     local descStr=getlocal("activity_midautumn_desc"..(self.selectedTabIndex+1))
    --     self.descLb:setString(descStr)
    -- end
end

function acMidAutumnDialog:tabClick(idx,isEffect)
    if isEffect==false then
    else
        PlayEffect(audioCfg.mouseClick)
    end
    local function realSwitchSubTab()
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
    realSwitchSubTab()
end

function acMidAutumnDialog:goTaskDialog()
    self.oldSelectedTabIndex=self.selectedTabIndex
    self:tabClickColor(1)
    self:tabClick(1,false)
end

function acMidAutumnDialog:hideTabAll()
    for i=1,2 do
        if self then
            if (self["layerTab"..i]~=nil) then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end
function acMidAutumnDialog:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType==nil then
        tabType=1
    end
    self:switchTab(tabType)
end

function acMidAutumnDialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end
   	if self["midAutumnTab"..tabType]==nil then
   		local tab
   		if(tabType==1)then
	   		tab=acMidAutumnLottery:new()
	   	elseif(tabType==2)then
	   		tab=acMidAutumnTask:new()
	   	end
	   	self["midAutumnTab"..tabType]=tab
	   	self["layerTab"..tabType]=tab:init(self.layerNum,self)
	   	self.bgLayer:addChild(self["layerTab"..tabType],0)
   	end
    for i=1,2 do
    	if(i==tabType)then
    		if(self["layerTab"..i]~=nil)then
    			self["layerTab"..i]:setPosition(ccp(0,0))
    			self["layerTab"..i]:setVisible(true)
                if self["midAutumnTab"..tabType].updateUI then
                    self["midAutumnTab"..tabType]:updateUI()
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


function acMidAutumnDialog:tick()
    if acMidAutumnVoApi:isEnd()==true then
        self:close()
        do return end
    end
    if self and self.bgLayer then
        for i=1,2 do
            if self["midAutumnTab"..i]~=nil and self["midAutumnTab"..i].tick then
                self["midAutumnTab"..i]:tick()
            end
        end
    end

    if self.isEnd~=acMidAutumnVoApi:acIsStop() then
        self.isEnd=acMidAutumnVoApi:acIsStop()
    end
end

function acMidAutumnDialog:refreshIconTipVisible()
    if acMidAutumnVoApi:acIsStop()==true then
        -- local canReward1=acMidAutumnVoApi:canRankReward(1)
        -- local canReward2=acMidAutumnVoApi:canRankReward(2)
        -- if canReward1==false and canReward2==false then
        --     if self.setIconTipVisibleByIdx then
        --         self:setIconTipVisibleByIdx(false,2)
        --     end
        -- else
        --     if self.setIconTipVisibleByIdx then
        --         self:setIconTipVisibleByIdx(true,2)
        --     end
        -- end
    end
end

function acMidAutumnDialog:dispose()
    if self.midAutumnTab1 then
        self.midAutumnTab1:dispose()
    end
    if self.midAutumnTab2 then
        self.midAutumnTab2:dispose()
    end

    self.layerTab1=nil
    self.layerTab2=nil
    
    self.midAutumnTab1=nil
    self.midAutumnTab2=nil

    self.isEnd=false
    self.descLb=nil

    G_rp("public/acMidAutumn/acMidAutumnImage")
end
