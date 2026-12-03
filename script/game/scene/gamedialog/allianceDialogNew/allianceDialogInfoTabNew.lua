allianceDialogInfoTabNew=commonDialog:new()

function allianceDialogInfoTabNew:new(tabType,layerNum,parent)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.tabType = tabType
    self.parentDialog = parent
    print("allianceDialogInfoTabNew:new")
    return nc
end

--设置或修改每个Tab页签
function allianceDialogInfoTabNew:resetTab()
    self:refreshTips(3)
    local index=0
    for k,v in pairs(self.allTabs) do
         local  tabBtnItem=v
         if index==0 then
         tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+20,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
         elseif index==1 then
         tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+24+tabBtnItem:getContentSize().width,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
         elseif index==2 then
         tabBtnItem:setPosition(521,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)

         end
         if index==self.selectedTabIndex then
             tabBtnItem:setEnabled(false)
         end
         index=index+1
    end
    self:tabClick(self.tabType - 1)
end


function allianceDialogInfoTabNew:getDataByType(type)
    if type==nil then
        type=0
    end
    if type==2 then
        local function getListHandler(fn,data)
            if base:checkServerData(data)==true then
                 if self~=nil and self.playerTab3~=nil then
                     self.playerTab3:refresh()
                 end
                  self:doUserHandler()

                allianceVoApi:setLastListTime(base.serverTime)
            end
        end
        if allianceVoApi:getNeedGetList() or allianceVoApi:getRankOrGoodNum()==0 then
            socketHelper:allianceList(getListHandler,1)
        else
            if self~=nil and self.playerTab3~=nil then
                self.playerTab3:refresh(true)
            end
            self:doUserHandler()
        end
    end
end

--点击tab页签 idx:索引
function allianceDialogInfoTabNew:tabClick(idx)

    if self.tableMemberTb1==nil then
        self.tableMemberTb1=allianceMemberVoApi:getMemberTab()
    end
    if self.tableMemberTb2==nil then
        self.tableMemberTb2=allianceMemberVoApi:getMemberTabByDonate()
    end
    if self.memberCellTb==nil then
        self.memberCellTb={}
    end

    if idx==0 then
        if self.bgLayer1==nil then
            self:initTabLayer1()
        else
            self.bgLayer1:setVisible(true)
            self.bgLayer1:setPosition(ccp(0,0))
        end
        if self.bgLayer2 then
          self.bgLayer2:setVisible(false)
          self.bgLayer2:setPosition(ccp(10000,0))
        end
        if self.bgLayer3 then
          self.bgLayer3:setVisible(false)
          self.bgLayer3:setPosition(ccp(10000,0))
        end  
    elseif idx==1 then
        if self.bgLayer2==nil then
            self:initTabLayer2()
        else
            self.bgLayer2:setVisible(true)
            self.bgLayer2:setPosition(ccp(0,0))
        end
        if self.bgLayer1 then
          self.bgLayer1:setVisible(false)
          self.bgLayer1:setPosition(ccp(10000,0))
        end
        if self.bgLayer3 then
          self.bgLayer3:setVisible(false)
          self.bgLayer3:setPosition(ccp(10000,0))
        end
    elseif idx==2 then
        if self.bgLayer3==nil then
            self:initTabLayer3()
        else
            self.bgLayer3:setVisible(true)
            self.bgLayer3:setPosition(ccp(0,0))
        end
        if self.bgLayer1 then
          self.bgLayer1:setVisible(false)
          self.bgLayer1:setPosition(ccp(10000,0))
        end
        if self.bgLayer2 then
          self.bgLayer2:setVisible(false)
          self.bgLayer2:setPosition(ccp(10000,0))
        end
    end
    self:tabClickColor(idx)
    self:resetForbidLayer()
end

--用户处理特殊需求,没有可以不写此方法
function allianceDialogInfoTabNew:doUserHandler()

end


function allianceDialogInfoTabNew:initTabLayer1()
    
    

    self.bgLayer1=CCLayer:create();
    local lbSize=22
    local lbHeight=180
    if G_getCurChoseLanguage()=="fr" then
        lbSize = 18
    elseif G_getCurChoseLanguage()=="de" then
        lbSize = 20
    elseif G_getCurChoseLanguage()=="ru" then
        lbSize = 18
    end
    local rankLb=GetTTFLabel(getlocal("alliance_list_scene_rank"),lbSize)
    rankLb:setAnchorPoint(ccp(0.5,0.5))
    rankLb:setPosition(ccp(83,G_VisibleSizeHeight-lbHeight))
    rankLb:setColor(G_subTitleColor)
    self.bgLayer1:addChild(rankLb)


    local memberLb=GetTTFLabelWrap(getlocal("alliance_scene_member_list"),lbSize,CCSizeMake(120,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    memberLb:setAnchorPoint(ccp(0.5,0.5))
    memberLb:setPosition(ccp(200,G_VisibleSizeHeight-lbHeight))
    memberLb:setColor(G_subTitleColor)
    self.bgLayer1:addChild(memberLb)

    
    local dutyLb=GetTTFLabel(getlocal("alliance_scene_member_duty"),lbSize)
    dutyLb:setAnchorPoint(ccp(0.5,0.5))
    dutyLb:setPosition(ccp(296,G_VisibleSizeHeight-lbHeight))
    dutyLb:setColor(G_subTitleColor)
    self.bgLayer1:addChild(dutyLb)

    local levelLb=GetTTFLabel(getlocal("RankScene_level"),lbSize)
    levelLb:setAnchorPoint(ccp(0.5,0.5))
    levelLb:setPosition(ccp(370,G_VisibleSizeHeight-lbHeight))
    levelLb:setColor(G_subTitleColor)
    self.bgLayer1:addChild(levelLb)
    
    local attackLb=GetTTFLabelWrap(getlocal("showAttackRank"),lbSize,CCSizeMake(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    attackLb:setAnchorPoint(ccp(0.5,0.5))
    attackLb:setPosition(ccp(457,G_VisibleSizeHeight-lbHeight+(attackLb:getContentSize().height-levelLb:getContentSize().height)/2))
    attackLb:setColor(G_subTitleColor)
    self.bgLayer1:addChild(attackLb)
    
    local operatorLb=GetTTFLabel(getlocal("alliance_list_scene_operator"),lbSize)
    operatorLb:setAnchorPoint(ccp(0.5,0.5))
    operatorLb:setPosition(ccp(542+operatorLb:getContentSize().width/4,G_VisibleSizeHeight-lbHeight))
    operatorLb:setColor(G_subTitleColor)
    self.bgLayer1:addChild(operatorLb)
    
    local amaxnum=playerCfg["allianceMember"][allianceVoApi:getSelfAlliance().level]
    self.memberNumLb=GetTTFLabel(getlocal("alliance_memberNum",{allianceVoApi:getSelfAlliance().num,amaxnum}),G_t11)
    self.memberNumLb:setAnchorPoint(ccp(0,0.5))
    self.memberNumLb:setPosition(ccp(50,60))
    self.memberNumLb:setTag(99)
    self.bgLayer1:addChild(self.memberNumLb)

      local function sendEmail()
          PlayEffect(audioCfg.mouseClick)
          if allianceVoApi:canSendAllianceEmail() then
            require "luascript/script/game/scene/gamedialog/emailDetailDialog"
            local td=emailDetailDialog:new(self.layerNum+1,nil,nil,getlocal("alliance_scene_all_member"),nil,nil,nil,true)
            local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),{},nil,nil,getlocal("alliance_scene_email"),false,self.layerNum+1)
            sceneGame:addChild(dialog,self.layerNum+1)
          else
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_email_num_max"),30)     
          end
      end
      -- local widthButton = 260
      -- local rect = CCRect(44,33,1,1)
      -- local function nilFunc()
        
      -- end
      -- local sNormal =LuaCCScale9Sprite:createWithSpriteFrameName("btnBlue1.png",rect,nilFunc)
      -- local sSelected =LuaCCScale9Sprite:createWithSpriteFrameName("btnBlue2.png",rect,nilFunc)
      -- local sDisabled =LuaCCScale9Sprite:createWithSpriteFrameName("btnBlue1.png",rect,nilFunc)
      -- sNormal:setContentSize(CCSizeMake(widthButton,60))
      -- sSelected:setContentSize(CCSizeMake(widthButton,60))
      -- sDisabled:setContentSize(CCSizeMake(widthButton,60))
      local sNormal =CCSprite:createWithSpriteFrameName("allianceQuitBtn.png")
      local sSelected =CCSprite:createWithSpriteFrameName("allianceQuitBtn_Down.png")
      local sDisabled =CCSprite:createWithSpriteFrameName("allianceQuitBtn_Down.png")

      local item = CCMenuItemSprite:create(sNormal, sSelected, sDisabled)  
      item:registerScriptTapHandler(sendEmail)
      
      local titleSize=28
      if G_getCurChoseLanguage()=="ru" then
            titleSize=23
      end

      local titleLb=GetTTFLabel(getlocal("alliance_send_email"),G_t8)
      titleLb:setAnchorPoint(ccp(0.5,0.5))
      titleLb:setPosition(getCenterPoint(item))
      item:addChild(titleLb)

      self.sendEmailMenu = CCMenu:createWithItem(item)
      self.sendEmailMenu:setPosition(ccp(480,66))

      -- self.settingsBtn=CCMenu:createWithItem(settingsItem)
      -- self.settingsBtn:setPosition(ccp(width/2,80))
      self.sendEmailMenu:setTouchPriority(-(self.layerNum-1)*20-4)
      self.bgLayer1:addChild(self.sendEmailMenu)
      self.sendEmailMenuPosition=ccp(self.sendEmailMenu:getPositionX(),self.sendEmailMenu:getPositionY())
    if tonumber(allianceVoApi:getSelfAlliance().role)==0 then
       self.sendEmailMenu:setPosition(ccp(3000,0))
    end

    self:initTableView1()
    self.bgLayer:addChild(self.bgLayer1,2)
end

function allianceDialogInfoTabNew:initTableView1()
    local function callBack1(...)
       return self:eventHandler1(...)
    end
    local hd1= LuaEventHandler:createHandler(callBack1)
    local height=0;
    self.tv1=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(self.bgLayer:getContentSize().width-50,G_VisibleSizeHeight-305),nil)
    self.tv1:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv1:setPosition(ccp(30,100))
    self.bgLayer1:addChild(self.tv1)
    self.tv1:setMaxDisToBottomOrTop(120)
end


--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function allianceDialogInfoTabNew:eventHandler1(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
     return SizeOfTable(self.tableMemberTb1)
   elseif fn=="tableCellSizeForIndex" then
       local tmpSize
            tmpSize=CCSizeMake(620,70)
       return  tmpSize
       
   elseif fn=="tableCellAtIndex" then
        
       local cell=CCTableViewCell:new()
       cell:autorelease()
       local rect = CCRect(0, 0, 50, 50);
       local capInSet = CCRect(20, 20, 10, 10);
       local function cellClick(hd,fn,idx)
           --return self:cellClick(idx)
       end
       
       if idx==0 then
           local bgSp=CCSprite:createWithSpriteFrameName("groupSelf.png");
           --bgSp:setAnchorPoint(ccp(0,0));
           bgSp:setPosition(ccp(310,35));
           bgSp:setScaleY(60/bgSp:getContentSize().height)
           bgSp:setScaleX(1200/bgSp:getContentSize().width)
           cell:addChild(bgSp)
       end

       
       self.memberCellTb[idx+1]=cell
       local lineSp=CCSprite:createWithSpriteFrameName("LineCross.png");
       lineSp:setAnchorPoint(ccp(0,0));
       lineSp:setPosition(ccp(0,0));
       cell:addChild(lineSp,1)

        local lbSize=25
        local lbHeight=35
        local lbWidth=30
        local lbColor=G_ColorWhite
        local loginTime=tonumber(self.tableMemberTb1[idx+1].logined_at)
        if  tonumber(base.serverTime)-loginTime>24*60*60*7 then
            lbColor=G_ColorGray
        end

        local rankLb=GetTTFLabel(self.tableMemberTb1[idx+1].rank2,G_t6)
        rankLb:setPosition(ccp(87-lbWidth,lbHeight))
        cell:addChild(rankLb)
        -- rankLb:setColor(lbColor)

        
        local showName = G_getShowNameForGm(self.tableMemberTb1[idx+1].uid,self.tableMemberTb1[idx+1].name)
        local memberLb=GetTTFLabel(showName,G_t6)
        memberLb:setPosition(ccp(203-lbWidth,lbHeight))
        cell:addChild(memberLb)
        memberLb:setColor(lbColor)
        
        local roleSp=nil
        local roleNum=tonumber(self.tableMemberTb1[idx+1].role)
        if roleNum==0 then
            roleSp=CCSprite:createWithSpriteFrameName("soldierIcon.png");
        elseif roleNum==1 then
            roleSp=CCSprite:createWithSpriteFrameName("deputyHead.png");
        elseif roleNum==2 then
            roleSp=CCSprite:createWithSpriteFrameName("positiveHead.png");
        end
        --[[
        local roleMember="alliance_role"..self.tableMemberTb1[idx+1].role
        local dutyLb=GetTTFLabel(getlocal(roleMember),lbSize)
        ]]
        roleSp:setPosition(ccp(300-lbWidth,lbHeight))
        cell:addChild(roleSp)
        roleSp:setTag(101)

        local levelLb=GetTTFLabel(self.tableMemberTb1[idx+1].level,G_t6)
        levelLb:setPosition(ccp(372-lbWidth,lbHeight))
        cell:addChild(levelLb)
        levelLb:setTag(102)
        -- levelLb:setColor(lbColor)
        
        local attackLb=GetTTFLabel(FormatNumber(self.tableMemberTb1[idx+1].fight),G_t6)
        attackLb:setPosition(ccp(458-lbWidth,lbHeight))
        cell:addChild(attackLb)
        attackLb:setTag(103)
        -- attackLb:setColor(lbColor)
        
        local function checkMember()
                if self.tv1:getIsScrolled()==true then
                        do
                            return
                        end
                end
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                
            local function showDialog(amemuinfo)
                allianceSmallDialog:showMember(getlocal("alliance_member_setting_title"),true,self.tableMemberTb1[idx+1],self.layerNum+1,{self,self.parentDialog},self.tv1, amemuinfo)
            end

            local function callback(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    showDialog(sData.data.amemuinfo)
                else
                    showDialog()
                end
            end
            socketHelper:user_getuserinfo(self.tableMemberTb1[idx+1].uid, callback)
        end
        local checkItem = GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",checkMember,nil,getlocal("alliance_list_check_info"),G_t8)
        checkItem:setScale(0.6)
        local checkMenu=CCMenu:createWithItem(checkItem);
        checkMenu:setPosition(ccp(G_VisibleSizeWidth-checkItem:getContentSize().width/2-30,lbHeight))
        checkMenu:setTouchPriority(-(self.layerNum-1)*20-2);
        cell:addChild(checkMenu)

       return cell;

       elseif fn=="ccTouchBegan" then
           self.isMoved=false
           return true
       elseif fn=="ccTouchMoved" then
           self.isMoved=true
       elseif fn=="ccTouchEnded"  then
           
       elseif fn=="ccScrollEnable" then
           if newGuidMgr:isNewGuiding()==true then
                return 0
           else
                return 1
           end
        end

end

function allianceDialogInfoTabNew:initTabLayer2()
    self.bgLayer2=CCLayer:create()
    self.bgLayer:addChild(self.bgLayer2,2)

    local lbSize=22
    local lbHeight=180
    local fontCount = 5
    local yOff = 0
    local xOff = 0
    if G_getCurChoseLanguage()=="de" then
        fontCount = 7
        lbSize = 18
        yOff = 13
    elseif G_getCurChoseLanguage()=="en" or G_getCurChoseLanguage()=="in" then
        lbSize = 18
        yOff = 13
    elseif G_getCurChoseLanguage()=="ru" then
        lbSize = 18
        yOff = 13
        xOff = 20
    end
    local rankLb=GetTTFLabel(getlocal("alliance_list_scene_rank"),lbSize)
    rankLb:setAnchorPoint(ccp(0.5,0.5))
    rankLb:setPosition(ccp(83,G_VisibleSizeHeight-lbHeight))
    rankLb:setColor(G_subTitleColor)
    self.bgLayer2:addChild(rankLb)
    
    local memberLb=GetTTFLabelWrap(getlocal("alliance_scene_member_list"),lbSize,CCSizeMake(120,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    memberLb:setAnchorPoint(ccp(0.5,0.5))
    memberLb:setPosition(ccp(160+30+40,G_VisibleSizeHeight-lbHeight))
    memberLb:setColor(G_subTitleColor)
    self.bgLayer2:addChild(memberLb)

    
    local dutyLb=GetTTFLabel(getlocal("alliance_scene_member_duty"),lbSize)
    dutyLb:setAnchorPoint(ccp(0.5,0.5))
    -- dutyLb:setPosition(ccp(276,G_VisibleSizeHeight-lbHeight))
    dutyLb:setPosition(ccp(350+25,G_VisibleSizeHeight-lbHeight))
    dutyLb:setColor(G_subTitleColor)
    self.bgLayer2:addChild(dutyLb)

    local levelLb=GetTTFLabel(getlocal("RankScene_level"),lbSize)
    levelLb:setAnchorPoint(ccp(0.5,0.5))
    levelLb:setPosition(ccp(430+20,G_VisibleSizeHeight-lbHeight))
    levelLb:setColor(G_subTitleColor)
    self.bgLayer2:addChild(levelLb)

    local attackLb=GetTTFLabelWrap(getlocal("alliance_donateWeek"),lbSize,CCSizeMake(120+xOff,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    attackLb:setAnchorPoint(ccp(0.5,0.5))
    attackLb:setPosition(ccp(555-xOff/2,G_VisibleSizeHeight-lbHeight+attackLb:getContentSize().height/2-levelLb:getContentSize().height/2-yOff))
    attackLb:setColor(G_subTitleColor)
    self.bgLayer2:addChild(attackLb)
    
    
    local donateLb=GetTTFLabelWrap(getlocal("alliance_donateDes"),lbSize,CCSizeMake(30*18,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    donateLb:setPosition(ccp(G_VisibleSizeWidth/2,65))
    self.bgLayer2:addChild(donateLb)

    self:initTableView2()
end
function allianceDialogInfoTabNew:initTableView2()
    local function callBack2(...)
       return self:eventHandler2(...)
    end
    local hd2= LuaEventHandler:createHandler(callBack2)
    self.tv2=LuaCCTableView:createWithEventHandler(hd2,CCSizeMake(self.bgLayer:getContentSize().width-50,G_VisibleSizeHeight-305),nil)
    self.tv2:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv2:setPosition(ccp(30,100))
    self.bgLayer2:addChild(self.tv2)
    self.tv2:setMaxDisToBottomOrTop(120)

end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function allianceDialogInfoTabNew:eventHandler2(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
       return SizeOfTable(self.tableMemberTb2)

   elseif fn=="tableCellSizeForIndex" then
       local tmpSize
            tmpSize=CCSizeMake(620,70)
       return  tmpSize
       
   elseif fn=="tableCellAtIndex" then
        
       local cell=CCTableViewCell:new()
       cell:autorelease()
       local rect = CCRect(0, 0, 50, 50);
       local capInSet = CCRect(20, 20, 10, 10);
       local function cellClick(hd,fn,idx)
           --return self:cellClick(idx)
       end
       
       if idx==0 then
           local bgSp=CCSprite:createWithSpriteFrameName("groupSelf.png");
           --bgSp:setAnchorPoint(ccp(0,0));
           bgSp:setPosition(ccp(310,35));
           bgSp:setScaleY(60/bgSp:getContentSize().height)
           bgSp:setScaleX(1200/bgSp:getContentSize().width)
           cell:addChild(bgSp)
       end

       
       self.memberCellTb[idx+1]=cell
       local lineSp=CCSprite:createWithSpriteFrameName("LineCross.png");
       lineSp:setAnchorPoint(ccp(0,0));
       lineSp:setPosition(ccp(0,0));
       cell:addChild(lineSp,1)

        local lbSize=25
        local lbHeight=35
        local lbWidth=30
        local lbColor=G_ColorWhite
        local loginTime=tonumber(self.tableMemberTb2[idx+1].logined_at)
        if  tonumber(base.serverTime)-loginTime>24*60*60*7 then
            lbColor=G_ColorGray
        end

        local rankLb=GetTTFLabel(self.tableMemberTb2[idx+1].rank3,G_t11)
        rankLb:setPosition(ccp(87-lbWidth,lbHeight))
        cell:addChild(rankLb)
        -- rankLb:setColor(lbColor)

        local showName = G_getShowNameForGm(self.tableMemberTb2[idx+1].uid,self.tableMemberTb2[idx+1].name)
        local memberLb=GetTTFLabel(showName,G_t11)
        memberLb:setPosition(ccp(203-lbWidth+30,lbHeight))
        cell:addChild(memberLb)
        memberLb:setColor(lbColor)
        
        local roleSp=nil
        local roleNum=tonumber(self.tableMemberTb2[idx+1].role)
        if roleNum==0 then
            roleSp=CCSprite:createWithSpriteFrameName("soldierIcon.png");
        elseif roleNum==1 then
            roleSp=CCSprite:createWithSpriteFrameName("deputyHead.png");
        elseif roleNum==2 then
            roleSp=CCSprite:createWithSpriteFrameName("positiveHead.png");
        end
        --[[
        local roleMember="alliance_role"..self.tableMemberTb2[idx+1].role
        local dutyLb=GetTTFLabel(getlocal(roleMember),lbSize)
        ]]
        roleSp:setPosition(ccp(300-lbWidth+75,lbHeight))
        cell:addChild(roleSp)
        roleSp:setTag(101)
       
        local levelLb=GetTTFLabel(self.tableMemberTb2[idx+1].level,G_t11)
        levelLb:setPosition(ccp(372-lbWidth+80,lbHeight))
        cell:addChild(levelLb)
        levelLb:setTag(102)
        -- levelLb:setColor(lbColor)
        
        local weekDonate
        if G_getWeekDay(self.tableMemberTb2[idx+1].donateTime,base.serverTime) then
            weekDonate=FormatNumber(tonumber(self.tableMemberTb2[idx+1].weekDonate))
        else
            weekDonate=0
        end
        local donateLb1=GetTTFLabel(weekDonate,G_t11)
        donateLb1:setPosition(ccp(468-lbWidth+90,lbHeight))
        cell:addChild(donateLb1)
        donateLb1:setTag(103)
        -- donateLb1:setColor(lbColor)
        
        -- local donateLb2=GetTTFLabel(FormatNumber(self.tableMemberTb2[idx+1].donate),lbSize)
        -- donateLb2:setPosition(ccp(562-lbWidth,lbHeight))
        -- cell:addChild(donateLb2)
        -- donateLb2:setTag(103)
        -- donateLb2:setColor(lbColor)


       return cell;

       elseif fn=="ccTouchBegan" then
           self.isMoved=false
           return true
       elseif fn=="ccTouchMoved" then
           self.isMoved=true
       elseif fn=="ccTouchEnded"  then
           
       elseif fn=="ccScrollEnable" then
           if newGuidMgr:isNewGuiding()==true then
                return 0
           else
                return 1
           end
        end

end

function allianceDialogInfoTabNew:initTabLayer3()
    self.bgLayer3=CCLayer:create()
    self.bgLayer:addChild(self.bgLayer3,2)

    local lbSize=22
    local lbHeight=180
    if G_getCurChoseLanguage()=="fr" or G_getCurChoseLanguage()=="ru" then
        lbSize = 18
    end

    self.noApplyPlayerLb=GetTTFLabelWrap(getlocal("alliance_noapply"),G_t5,CCSizeMake(30*20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    self.noApplyPlayerLb:setPosition(ccp(self.bgLayer3:getContentSize().width/2,self.bgLayer3:getContentSize().height/2))
    -- self.noApplyPlayerLb:setColor(G_ColorGray)
    self.bgLayer3:addChild(self.noApplyPlayerLb)
    if SizeOfTable(allianceApplicantVoApi:getApplicantTab())==0 then
        self.noApplyPlayerLb:setVisible(true)
    else
        self.noApplyPlayerLb:setVisible(false)
    end

    local xPos = 67
    if G_getCurChoseLanguage()=="fr" then
        xPos = 35
    elseif G_getCurChoseLanguage()=="en" or G_getCurChoseLanguage()=="de" then
        xPos = 50 
    end

    local memberLb=GetTTFLabelWrap(getlocal("alliance_scene_member_list"),G_t4,CCSizeMake(120,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)

    memberLb:setAnchorPoint(ccp(0,0.5))
    memberLb:setPosition(ccp(xPos,G_VisibleSizeHeight-lbHeight))
    -- memberLb:setColor(G_ColorGreen)
    self.bgLayer3:addChild(memberLb)

    xPos = 191
    if G_getCurChoseLanguage()=="fr" then
        xPos = 204
    end

    local levelLb=GetTTFLabel(getlocal("RankScene_level"),G_t4)
    levelLb:setAnchorPoint(ccp(0,0.5))
    levelLb:setPosition(ccp(xPos,G_VisibleSizeHeight-lbHeight))
    -- levelLb:setColor(G_ColorGreen)
    self.bgLayer3:addChild(levelLb)
    
    local attackLb=GetTTFLabel(getlocal("showAttackRank"),G_t4)
    attackLb:setAnchorPoint(ccp(0,0.5))
    attackLb:setPosition(ccp(265,G_VisibleSizeHeight-lbHeight))
    -- attackLb:setColor(G_ColorGreen)
    self.bgLayer3:addChild(attackLb)
    
    local operatorLb=GetTTFLabel(getlocal("alliance_list_scene_operator"),G_t4)
    operatorLb:setAnchorPoint(ccp(0,0.5))
    operatorLb:setPosition(ccp(471,G_VisibleSizeHeight-lbHeight))
    -- operatorLb:setColor(G_ColorGreen)
    self.bgLayer3:addChild(operatorLb)
    
    local function refuseAllMember()
        local function refuseAllCallBack(fn,data)
            if base:checkServerData(data)==true then
                for k,v in pairs(allianceApplicantVoApi:getApplicantTab()) do
                    if v~=nil and v.uid~=nil then
                        local mUid=v.uid
                        allianceApplicantVoApi:deleteApplicantByUid(mUid)
                    end
                end
                self.tv3:reloadData()
                self:refreshTips(3)
            end
        end
        socketHelper:allianceDeny(allianceVoApi:getSelfAlliance().aid,nil,refuseAllCallBack)
    
    end

    if G_getCurChoseLanguage()=="in" then
        self.refuseButton = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",refuseAllMember,nil,getlocal("alliance_refuse_all"),G_t8)
        self.refuseButton:setScale(1.0)
    else
        self.refuseButton = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",refuseAllMember,nil,getlocal("alliance_refuse_all"),G_t8)
        self.refuseButton:setScale(0.9)
    end
    local checkMenu=CCMenu:createWithItem(self.refuseButton);
    checkMenu:setPosition(ccp(G_VisibleSizeWidth/2,60))
    checkMenu:setTouchPriority(-(self.layerNum-1)*20-4);
    self.bgLayer3:addChild(checkMenu)
    if SizeOfTable(allianceApplicantVoApi:getApplicantTab())==0 then
        self.refuseButton:setEnabled(false)
    end
    self:initTableView3()
end
function allianceDialogInfoTabNew:initTableView3()
   local function callBack3(...)
       return self:eventHandler3(...)
    end
    local hd3= LuaEventHandler:createHandler(callBack3)
    self.tv3=LuaCCTableView:createWithEventHandler(hd3,CCSizeMake(self.bgLayer:getContentSize().width-10,G_VisibleSize.height-305),nil)
    self.tv3:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv3:setPosition(ccp(30,100))
    self.bgLayer3:addChild(self.tv3)
    self.tv3:setMaxDisToBottomOrTop(120)

end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function allianceDialogInfoTabNew:eventHandler3(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
      return SizeOfTable(allianceApplicantVoApi:getApplicantTab())
    elseif fn=="tableCellSizeForIndex" then
      return  CCSizeMake(620,70)
    elseif fn=="tableCellAtIndex" then
      local cell=CCTableViewCell:new()
      cell:autorelease()
      local rect = CCRect(0, 0, 50, 50);
      local capInSet = CCRect(20, 20, 10, 10);
      local function cellClick(hd,fn,idx)
       --return self:cellClick(idx)
      end
      local lineSp=CCSprite:createWithSpriteFrameName("LineCross.png");
      lineSp:setAnchorPoint(ccp(0,0));
      lineSp:setPosition(ccp(0,0));
      cell:addChild(lineSp,1)

      local lbSize=25
      local lbHeight=35
      local lbWidth=30

      local applicantItem = allianceApplicantVoApi:getApplicantTab()[idx+1]
      local showName = G_getShowNameForGm(applicantItem.uid,applicantItem.name)
      local memberLb=GetTTFLabel(showName,G_t11)
      memberLb:setPosition(ccp(107-lbWidth,lbHeight))
      cell:addChild(memberLb)
      memberLb:setColor(G_ColorWhite)

      local levelLb=GetTTFLabel(applicantItem.level,G_t11)
      levelLb:setPosition(ccp(213-lbWidth,lbHeight))
      cell:addChild(levelLb)

      local attackLb=GetTTFLabel(FormatNumber(applicantItem.fight),G_t11)
      attackLb:setPosition(ccp(294-lbWidth,lbHeight))
      cell:addChild(attackLb)

      local function acceptMember()
        if self.tv3:getIsScrolled()==true then
                    do
                        return
                    end
        end
        if allianceDomainVoApi:checkDomainWarStartAndSignUp()==true then
            smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("allianceDomain_war_battle_no_join_2"),nil,self.layerNum+1)
            do return end
        end
        local function acceptCallBack(fn,data)

            --[[local sData=G_Json.decode(tostring(data))
            base:cancleWait()
            base:cancleNetWait()
            if sData.ret==-8010 then --已加入别人军团后弹出面板并前台删除数据
                local codeStr="backstage"..RemoveFirstChar(sData.ret)
                smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt")..sData.ret,getlocal(codeStr),nil,8,nil,sureCallBackHandler)
                local mUid=allianceApplicantVoApi:getApplicantTab()[idx+1].uid
                allianceApplicantVoApi:deleteApplicantByUid(mUid)
                self.tv3:reloadData()
                self:refreshTips(3)
                do
                    return
                end
            end--]]
            

            local ret,sData=base:checkServerData(data)
            if ret==true then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_successfulOperation"),30)
                local alliance=allianceVoApi:getSelfAlliance()
                local params = {allianceName=alliance.name}
                if sData.data.cPlace then
                    params.x=sData.data.cPlace[1]
                    params.y=sData.data.cPlace[2]
                    params.baseUid=sData.data.cPlace[3]
                end
                chatVoApi:sendUpdateMessage(7,params)
                --[[
                local mUid=allianceApplicantVoApi:getApplicantTab()[idx+1].uid
                allianceApplicantVoApi:delseteApplicantByUid(mUid)
                ]]
                self.tv3:reloadData()
                G_isRefreshAllianceApplicantTb=true
                --工会活动刷新数据
                activityVoApi:updateAc("fbReward")
                activityVoApi:updateAc("allianceLevel")
                activityVoApi:updateAc("allianceFight")
                G_getAlliance()
                self:refreshTips(3)
            elseif sData.ret==-8010 then --已加入别人军团后弹出面板并前台删除数据
                local mUid=allianceApplicantVoApi:getApplicantTab()[idx+1].uid
                allianceApplicantVoApi:deleteApplicantByUid(mUid)
                self.tv3:reloadData()
                self:refreshTips(3)
                do return end
            end
        end
        socketHelper:allianceAccept(allianceVoApi:getSelfAlliance().aid,allianceApplicantVoApi:getApplicantTab()[idx+1].uid,acceptCallBack)

      end
      local acceptItem = GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",acceptMember,nil,getlocal("accpet"),G_t8)
      acceptItem:setScale(0.6)
      local acceptMenu=CCMenu:createWithItem(acceptItem);
      acceptMenu:setPosition(ccp(G_VisibleSizeWidth-acceptItem:getContentSize().width/2-40,lbHeight))
      acceptMenu:setTouchPriority(-(self.layerNum-1)*20-2);
      cell:addChild(acceptMenu)

      local function refuseMember()
        if self.tv3:getIsScrolled()==true then
                    do
                        return
                    end
        end
        
        local function refuseCallBack(fn,data)
            if base:checkServerData(data)==true then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_successfulOperation"),30)
                self.tv3:reloadData()
                self:refreshTips(3)
            end
        end
        socketHelper:allianceDeny(allianceVoApi:getSelfAlliance().aid,allianceApplicantVoApi:getApplicantTab()[idx+1].uid,refuseCallBack)
      end
      local refuseItem = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",refuseMember,nil,getlocal("alliance_request_refuse"),G_t8)
      refuseItem:setScale(0.6)
      local refuseMenu=CCMenu:createWithItem(refuseItem);
      refuseMenu:setPosition(ccp(G_VisibleSizeWidth-refuseItem:getContentSize().width/2-160,lbHeight))
      refuseMenu:setTouchPriority(-(self.layerNum-1)*20-2);
      cell:addChild(refuseMenu)

      return cell;

    elseif fn=="ccTouchBegan" then
      self.isMoved=false
      return true
    elseif fn=="ccTouchMoved" then
      self.isMoved=true
    elseif fn=="ccTouchEnded"  then
       
    elseif fn=="ccScrollEnable" then
      if newGuidMgr:isNewGuiding()==true then
          return 0
      else
          return 1
      end
    end

end

function allianceDialogInfoTabNew:tick()
  if self.selectedTabIndex==0 then
        local alliance=allianceVoApi:getSelfAlliance()
        if alliance then
            if self.sendEmailMenu then
                if tonumber(allianceVoApi:getSelfAlliance().role)~=0 then
                    --self.settingsBtn:setVisible(true)
                    --self.settingsBtn:setEnabled(true)
                    self.sendEmailMenu:setPosition(self.sendEmailMenuPosition)
                    --self.sendMenu:setPosition(self.sendMenuPosition)

                else
                    --self.settingsBtn:setVisible(false)
                    --self.settingsBtn:setEnabled(false)
                    self.sendEmailMenu:setPosition(ccp(3000,80))
                    --self.sendMenu:setPosition(ccp(3000,80))
                end
            end
        end

        if G_isRefreshAllianceMemberTb==true then
            self.tableMemberTb1=allianceMemberVoApi:getMemberTab()
            self.tableMemberTb2=allianceMemberVoApi:getMemberTabByDonate()
            self.tv1:reloadData()
            if self.tv2 then
              self.tv2:reloadData()
            end
            G_isRefreshAllianceMemberTb=false
        end
        if allianceVoApi:getSelfAlliance() and allianceVoApi:getSelfAlliance().level then
            local amaxnum=playerCfg["allianceMember"][allianceVoApi:getSelfAlliance().level]
            if self.memberNumLb then
                self.memberNumLb:setString(getlocal("alliance_memberNum",{SizeOfTable(self.tableMemberTb1),amaxnum}))
            end
        end
  elseif self.selectedTabIndex==1 then
      if G_isRefreshAllianceMemberTb==true then
          self.tableMemberTb1=allianceMemberVoApi:getMemberTab()
          self.tableMemberTb2=allianceMemberVoApi:getMemberTabByDonate()
          self.tv2:reloadData()
          if self.tv1 then
              self.tv1:reloadData()
          end
          G_isRefreshAllianceMemberTb=false
      end

  elseif self.selectedTabIndex==2 then
      if G_isRefreshAllianceApplicantTb==true then
          self.tv3:reloadData()
          G_isRefreshAllianceApplicantTb=false
      end
      
      if SizeOfTable(allianceApplicantVoApi:getApplicantTab())==0 then
          self.refuseButton:setEnabled(false)
          self.noApplyPlayerLb:setVisible(true)
      else
          self.refuseButton:setEnabled(true)
          self.noApplyPlayerLb:setVisible(false)
      end
      


  end
end

function allianceDialogInfoTabNew:setTipsVisibleByIdx(isVisible,idx,num)
    if self==nil then
        do
            return 
        end
    end
    local tabBtnItem=self.allTabs[idx]
    local temTabBtnItem=tolua.cast(tabBtnItem,"CCNode")
    local tipSp=temTabBtnItem:getChildByTag(10)
    if tipSp~=nil then
        if tipSp:isVisible()~=isVisible then
            tipSp:setVisible(isVisible)
        end
        if tipSp:isVisible()==true then
            local numLb=tolua.cast(tipSp:getChildByTag(11),"CCLabelTTF")
            if numLb~=nil then
                if num and numLb:getString()~=tostring(num) then
                    numLb:setString(num)
                    local width=36
                    if numLb:getContentSize().width+10>width then
                        width=numLb:getContentSize().width+10
                    end
                    tipSp:setContentSize(CCSizeMake(width,36))
                    numLb:setPosition(getCenterPoint(tipSp))
                end
            end
        end
    end
end

function allianceDialogInfoTabNew:refreshTips(idx)
    local count=0
    if idx==3 then
        local applylist=allianceApplicantVoApi:getApplicantTab()
        if applylist then
          count=SizeOfTable(applylist)
        end
    end
    if count>0 then
        self:setTipsVisibleByIdx(true,idx,count)
    else
        self:setTipsVisibleByIdx(false,idx)
    end
end

function allianceDialogInfoTabNew:dispose()
    self.tabType = nil
    self.parentDialog = nil
    self=nil
end
