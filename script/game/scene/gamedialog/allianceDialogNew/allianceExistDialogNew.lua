allianceExistDialogNew=commonDialog:new()

function allianceExistDialogNew:new(layerNum,searchName)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    nc.layerNum=layerNum
    nc.searchName=searchName
    G_ap("boatImage/pressedPkg/newUI_image/newAllianceImage") 
   -- CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/newUI_image/newAllianceImage.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/allianceActiveImage.plist")
    return nc
end

function allianceExistDialogNew:initBg()
    local width=self.bgLayer:getContentSize().width
    local height=self.bgLayer:getContentSize().height
    self.panelLineBg:setContentSize(CCSizeMake(width - 37,height-114))
    self.panelLineBg:setAnchorPoint(ccp(0.5,0))
    self.panelLineBg:setPosition(ccp(width/2,28))

    local headBg = CCSprite:createWithSpriteFrameName("player_titleBg.jpg")
    headBg:setAnchorPoint(ccp(0.5,1))
    self.bgLayer:addChild(headBg)
    headBg:setPosition(ccp(width/2,height - 80))

    local function cellClick(hd,fn,idx)
    end
    local bg =LuaCCScale9Sprite:createWithSpriteFrameName("player_bgSmall.png",CCRect(20, 20, 10, 10),cellClick)
    bg:setContentSize(CCSizeMake(G_VisibleSizeWidth-40, height - 80 - headBg:getContentSize().height - 30))
    bg:setAnchorPoint(ccp(0.5,0))
    bg:setTouchPriority(-(self.layerNum-1)*20-2)
    bg:setPosition(width/2, 30)
    self.bgLayer:addChild(bg) 
end

function allianceExistDialogNew:doUserHandler()
    self:initNewTabLayer1()
    self:initBottomBtns()
    G_WeakTb.allianceDialog=self
end

function allianceExistDialogNew:initNewTabLayer1()

    local width=self.bgLayer:getContentSize().width
    local height=self.bgLayer:getContentSize().height

    local txtSize = 25
    local alliance=allianceVoApi:getSelfAlliance()

    local btnY = 80

    local headBs = CCSprite:createWithSpriteFrameName("newAlliance_titleBg.jpg")
    headBs:setAnchorPoint(ccp(0.5,0))
    self.bgLayer:addChild(headBs,4)
    
    local headBsBox=LuaCCScale9Sprite:createWithSpriteFrameName("newAlliance_titleBox.png",CCRect(212,130,1,1),function () do return end end)
    headBsBox:setContentSize(CCSizeMake(headBs:getContentSize().width+4,headBs:getContentSize().height + 40))--230
    headBs:addChild(headBsBox)
    headBsBox:setAnchorPoint(ccp(0.5,0.5))
    headBsBox:setPosition(ccp(headBs:getContentSize().width/2,headBsBox:getContentSize().height/2))

    headBs:setPosition(ccp(width/2,height - 90 - headBsBox:getContentSize().height))

    local function showCreateFlagFunc()
        if base.allianceFlagSwitch~=1 then
            do return end
        end
        if allianceVoApi:getSelfAlliance() and allianceVoApi:getSelfAlliance().role and tonumber(allianceVoApi:getSelfAlliance().role)<1 then 
            do return end
        end
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        allianceFlagVoApi:showSelectAllianceFlagDialog(self.layerNum+1)
    end
    local icon = LuaCCSprite:createWithSpriteFrameName("newAlliance_icon.png",showCreateFlagFunc)
    icon:setAnchorPoint(ccp(0.5,0.5))
    icon:setPosition(100,headBs:getContentSize().height/2+10)
    icon:setTouchPriority(-(self.layerNum-1)*20-4)
    headBs:addChild(icon)

    -- 军团旗帜
    if base.allianceFlagSwitch==1 then
        -- 隐藏默认
        icon:setOpacity(0)

        if alliance.allianceFlag and SizeOfTable(alliance.allianceFlag)==SizeOfTable(allianceFlagCfg.list) then
        else
            local flagType = allianceFlagVoApi:getDefaultFlag(alliance.name)
            allianceFlagVoApi:setFlagType(flagType)
            allianceFlagVoApi:setTmpFlagType(flagType)
        end
        local allianceSp,allianceIcon = allianceFlagVoApi:getCurFlagAndIcon(nil,nil,true)
        if allianceSp and allianceIcon then
            allianceSp:setScale(icon:getContentSize().height/allianceSp:getContentSize().height)
            allianceSp:setAnchorPoint(ccp(0.5,0.5))
            allianceSp:setPosition(ccp(100,headBs:getContentSize().height/2+10))

            allianceIcon:setAnchorPoint(ccp(0.5,0.5))
            allianceIcon:setPosition(allianceSp:getContentSize().width/2,allianceSp:getContentSize().height/2+15)
            allianceSp:addChild(allianceIcon,1)

            local pole = CCSprite:createWithSpriteFrameName("alliancePole.png")
            pole:setPosition(allianceSp:getContentSize().width/2,allianceSp:getContentSize().height+12)
            pole:setAnchorPoint(ccp(0.5,1))
            allianceSp:addChild(pole,-1)

            headBs:addChild(allianceSp,2)

            local bgParticle = CCParticleSystemQuad:create("public/allianceFlag/allianceFlagLight_1.plist")
            bgParticle:setPositionType(kCCPositionTypeGrouped)
            bgParticle:setPosition(ccp(allianceSp:getPositionX(),allianceSp:getPositionY()-allianceSp:getContentSize().height/2))
            bgParticle:setAutoRemoveOnFinish(true)
            headBs:addChild(bgParticle,1)
            bgParticle:resetSystem()

            allianceFlagVoApi:setUIObjAtAllianceInfo(allianceSp,allianceIcon)

            if allianceVoApi:getSelfAlliance() and allianceVoApi:getSelfAlliance().role and tonumber(allianceVoApi:getSelfAlliance().role)>0 then
                local editLb = GetTTFLabelWrap(getlocal("alliance_flag_edit_prompt"),18,CCSizeMake(160,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter,"Helvetica-bold")
                editLb:setAnchorPoint(ccp(0.5,1))
                editLb:setPosition(ccp(allianceSp:getPositionX(),allianceSp:getPositionY()-30))
                editLb:setOpacity(0)
                headBs:addChild(editLb,3)

                local delayTime1 = CCDelayTime:create(1.5)
                local showIn1 = CCFadeIn:create(0.5)
                local delayTime2 = CCDelayTime:create(0.3)
                local showOut1 = CCFadeOut:create(0.5)
                local showIn2 = CCFadeIn:create(0.5)
                local delayTime3 = CCDelayTime:create(0.3)
                local showOut2 = CCFadeOut:create(0.5)
                local delayTime4 = CCDelayTime:create(1.5)
                local acArr = CCArray:create()
                acArr:addObject(delayTime1)
                acArr:addObject(showIn1)
                acArr:addObject(delayTime2)
                acArr:addObject(showOut1)
                acArr:addObject(showIn2)
                acArr:addObject(delayTime3)
                acArr:addObject(showOut2)
                acArr:addObject(delayTime4)
                local seq=CCSequence:create(acArr)
                editLb:runAction(CCRepeatForever:create(seq))
            end
        end
    end

    self.myAllianceLv = GetTTFLabel(getlocal("fightLevel",{alliance.level}),G_t4)
    self.myAllianceLv:setAnchorPoint(ccp(0.5,0))
    self.myAllianceLv:setPosition(100,20)
    -- self.myAllianceLv:setColor(ccc3(37,180,255))
    headBs:addChild(self.myAllianceLv)

    local leftPosX = 220
    local rightPosX = 400
    local numAddPos = 30--图标跟文字和数量之间的间隔
    local buttomY = 50 -- 第二行Y坐标
    local posY = 130--headBs:getContentSize().height/2-30 -- 第一行Y坐标
    local jiange = 2 -- 属性描述和属性值之间的间隔
    local allianceNameWidth = width-200
    if G_getCurChoseLanguage() =="ar" then
        allianceNameWidth = 300
    end
    self.myAllianceName = GetTTFLabelWrap(alliance.name,G_t9,CCSizeMake(allianceNameWidth,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    self.myAllianceName:setAnchorPoint(ccp(0.5,0.5))
    self.myAllianceName:setPosition(headBs:getContentSize().width/2,headBs:getContentSize().height+30)
    self.myAllianceName:setColor(G_ColorWhite)
    headBs:addChild(self.myAllianceName)

    local function changeName( ... )
        if G_checkClickEnable()==false then
            do
            return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        require "luascript/script/game/scene/gamedialog/mergerServersChangeNameDialog"
        mergerServersChangeNameDialog:create(self.layerNum+1,getlocal("alliance_changeName"),getlocal("alliance_changeContent",{getlocal("alliance_list_scene_name"),getlocal("alliance_list_scene_name"),getlocal("alliance_list_scene_name")}),2)
    end
    if alliance and alliance.name and string.find(alliance.name,"@")~=nil then
        self.changeNameItem = GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",changeName,nil,getlocal("changename"),28)
        self.changeNameItem:setScale(0.6)
        self.changeNameItem:setAnchorPoint(ccp(1,1))
        local changeNameMenu=CCMenu:createWithItem(self.changeNameItem);
        changeNameMenu:setPosition(ccp(headBs:getContentSize().width-10,headBs:getContentSize().height-10))
        changeNameMenu:setTouchPriority(-(self.layerNum-1)*20-4);
        headBs:addChild(changeNameMenu)
    end

    self.myAllianceLeader = GetTTFLabelWrap(getlocal("alliance_info_leader",{G_getShowNameForGm(alliance.leaderId,alliance.leaderName)}),G_t4,CCSizeMake(allianceNameWidth,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    self.myAllianceLeader:setAnchorPoint(ccp(0.5,1))
    self.myAllianceLeader:setPosition(372,headBs:getContentSize().height-25)
    headBs:addChild(self.myAllianceLeader)

    -- local iconScale=0.8

    local textSize=25
    if  G_getCurChoseLanguage()=="ru" or G_getCurChoseLanguage()=="nl" or G_getCurChoseLanguage()=="de" or G_getCurChoseLanguage()=="en" or  G_getCurChoseLanguage()=="thai" or G_getCurChoseLanguage()=="in" then
        textSize=20
    end

    local myAllianceAttackSp = CCSprite:createWithSpriteFrameName("newAlliance_iconFight.png")
    myAllianceAttackSp:setAnchorPoint(ccp(0.5,0.5))
    myAllianceAttackSp:setPosition(leftPosX,posY)
    headBs:addChild(myAllianceAttackSp)
    -- myAllianceAttackSp:setScale(iconScale)
    
    local myAllianceAttackName = GetTTFLabel(getlocal("showAttackRank"),G_t4)
    myAllianceAttackName:setAnchorPoint(ccp(0,0))
    myAllianceAttackName:setPosition(leftPosX+numAddPos,posY + jiange)
    headBs:addChild(myAllianceAttackName)

    self.myAllianceAttack = GetTTFLabel(FormatNumber(alliance.fight),G_t11)
    self.myAllianceAttack:setAnchorPoint(ccp(0,1))
    self.myAllianceAttack:setPosition(leftPosX+numAddPos,posY - jiange)
    headBs:addChild(self.myAllianceAttack)
    -- self.myAllianceAttack:setColor(G_ColorYellow2)

    local myAllianceNumSp = CCSprite:createWithSpriteFrameName("newAlliance_iconMember.png")
    myAllianceNumSp:setAnchorPoint(ccp(0.5,0.5))
    myAllianceNumSp:setPosition(rightPosX,posY)
    headBs:addChild(myAllianceNumSp)
    -- myAllianceNumSp:setScale(iconScale)

    local myAllianceNumName = GetTTFLabel(getlocal("alliance_scene_member_num"),G_t4)
    myAllianceNumName:setAnchorPoint(ccp(0,0))
    myAllianceNumName:setPosition(rightPosX+numAddPos,posY + jiange)
    headBs:addChild(myAllianceNumName)

    local memberNum=0
    local memberTab=allianceMemberVoApi:getMemberTab()
    if memberTab then
        memberNum=SizeOfTable(memberTab)
    end
    local amaxnum=playerCfg["allianceMember"][alliance.level]
    self.myAllianceNum = GetTTFLabel(getlocal("scheduleChapter",{memberNum,amaxnum}),G_t11)
    self.myAllianceNum:setAnchorPoint(ccp(0,1))
    self.myAllianceNum:setPosition(rightPosX+numAddPos,posY - jiange)
    headBs:addChild(self.myAllianceNum)
    -- self.myAllianceNum:setColor(G_ColorYellow2)

    local myAlliancePointSp = CCSprite:createWithSpriteFrameName("newAlliance_iconMoney.png")
    myAlliancePointSp:setAnchorPoint(ccp(0.5,0.5))
    myAlliancePointSp:setPosition(leftPosX,buttomY)
    headBs:addChild(myAlliancePointSp)
    -- myAlliancePointSp:setScale(0.85*0.8)
    local myAlliancePointName = GetTTFLabelWrap(getlocal("alliance_funds"),G_t4,CCSizeMake(120,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    myAlliancePointName:setAnchorPoint(ccp(0,0))
    myAlliancePointName:setPosition(leftPosX+numAddPos,buttomY + jiange)
    headBs:addChild(myAlliancePointName)

    self.myAlliancePoint = GetTTFLabel(FormatNumber(alliance.point),G_t11)
    self.myAlliancePoint:setAnchorPoint(ccp(0,1))
    self.myAlliancePoint:setPosition(leftPosX+numAddPos,buttomY - jiange)
    headBs:addChild(self.myAlliancePoint)
    -- self.myAlliancePoint:setColor(G_ColorYellow2)

    local myAllianceRankSp = CCSprite:createWithSpriteFrameName("newAlliance_iconRank.png")
    myAllianceRankSp:setAnchorPoint(ccp(0.5,0.5))
    myAllianceRankSp:setPosition(rightPosX,buttomY)
    headBs:addChild(myAllianceRankSp)
    -- myAllianceRankSp:setScale(0.8*0.8)
    
    local myAllianceRankName = GetTTFLabel(getlocal("rank"),G_t4)
    myAllianceRankName:setAnchorPoint(ccp(0,0))
    myAllianceRankName:setPosition(rightPosX+numAddPos,buttomY + jiange)
    headBs:addChild(myAllianceRankName)

    self.myAllianceRank = GetTTFLabel(FormatNumber(alliance.rank),G_t11)
    self.myAllianceRank:setAnchorPoint(ccp(0,1))
    self.myAllianceRank:setPosition(rightPosX+numAddPos,buttomY - jiange)
    headBs:addChild(self.myAllianceRank)
    -- self.myAllianceRank:setColor(G_ColorYellow2)


    local function callBack(...)
       return self:eventHandlerNew(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tvNew=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(width-40,height-headBsBox:getContentSize().height - 225),nil)
    --self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tvNew:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tvNew:setAnchorPoint(ccp(0,0))
    self.tvNew:setPosition(ccp(20,130))
    self.bgLayer:addChild(self.tvNew)
    self.tvNew:setMaxDisToBottomOrTop(120)
end


function allianceExistDialogNew:eventHandlerNew(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return 1
  elseif fn=="tableCellSizeForIndex" then
      local tmpSize
            tmpSize=CCSizeMake(self.bgLayer:getContentSize().width-40,550)
      return  tmpSize
  elseif fn=="tableCellAtIndex" then
      local cell=CCTableViewCell:new()
      cell:autorelease()
      -- cell:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-40,550))
      local cellWidth = self.bgLayer:getContentSize().width-40--cell:getContentSize().width
      local cellHeight = 550--cell:getContentSize().height
      local alliance=allianceVoApi:getSelfAlliance()

      local h = cellHeight

      local titleSize = 28
      

      -- h= h-noticeLb:getContentSize().height-5
      local bgH = 185
      if(G_isIphone5()==true or G_isIphoneX() == true)then
          bgH = 250
      end
      local capInSet = CCRect(289, 150, 2, 2) 
      local function touch()
      end
      local noticeBg =LuaCCScale9Sprite:createWithSpriteFrameName("newAlliance_contentBg.png",capInSet,touch)
      noticeBg:setContentSize(CCSizeMake(cellWidth-20,bgH))
      noticeBg:ignoreAnchorPointForPosition(false)
      noticeBg:setAnchorPoint(ccp(0.5,1))
      noticeBg:setPosition(ccp(cellWidth/2,h))
      noticeBg:setIsSallow(false)
      noticeBg:setTouchPriority(-(self.layerNum-1)*20-2)
      cell:addChild(noticeBg,1)

      local noticeLb = GetTTFLabelWrap(getlocal("alliance_noticeNew"),G_t4,CCSizeMake(cellWidth-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
      noticeLb:setAnchorPoint(ccp(0.5,0.5))
      noticeLb:setPosition(noticeBg:getContentSize().width/2,noticeBg:getContentSize().height - 22)
      noticeBg:addChild(noticeLb)

      local notice = alliance.notice
      self.notice = notice
      if notice == nil or string.len(notice) <= 0 then
        notice = getlocal("alliance_noteIfNil")
      end
      self.noticeValueLable=GetTTFLabelWrap(notice,G_t6,CCSize(noticeBg:getContentSize().width-40,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
      self.noticeValueLable:setAnchorPoint(ccp(0.5,1))
      self.noticeValueLable:setPosition(ccp(noticeBg:getContentSize().width/2,noticeBg:getContentSize().height-50))
      -- self.noticeValueLable:setColor(G_ColorYellow)
      noticeBg:addChild(self.noticeValueLable)

      h= h-noticeBg:getContentSize().height-5

      local joinSp = LuaCCScale9Sprite:createWithSpriteFrameName("newAlliance_contentBg.png",capInSet,function ()end)
      joinSp:setAnchorPoint(ccp(0.5,1))
      joinSp:setPosition(ccp(cellWidth/2,h))
      joinSp:setContentSize(CCSizeMake(cellWidth-20,bgH))
      cell:addChild(joinSp)

      h= h-joinSp:getContentSize().height-5
      
      local joinTitle = GetTTFLabelWrap(getlocal("alliance_join_condition"),G_t4,CCSizeMake(joinSp:getContentSize().width-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
      joinTitle:setAnchorPoint(ccp(0.5,0.5))
      joinTitle:setPosition(joinSp:getContentSize().width/2,joinSp:getContentSize().height - 22)
      joinSp:addChild(joinTitle)

      local joinTypeTitle = GetTTFLabelWrap(getlocal("alliance_join_type"),G_t4,CCSizeMake(150,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
      joinTypeTitle:setAnchorPoint(ccp(0,0.5))
      joinTypeTitle:setPosition(20,joinSp:getContentSize().height/4*3-20)
      joinSp:addChild(joinTypeTitle)

      local defaultWidth2 = cellWidth-200
      local fontSize = 25
      if G_getCurChoseLanguage() =="de" or G_getCurChoseLanguage() =="en" or G_getCurChoseLanguage() =="nl" then
          fontSize = 22
      end
      local joinType=0
      if alliance and alliance.type then
         joinType=alliance.type
      end
      self.joinTypeLb = GetTTFLabelWrap(getlocal("alliance_apply"..joinType),G_t6,CCSizeMake(defaultWidth2,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
      self.joinTypeLb:setAnchorPoint(ccp(0,0.5))
      self.joinTypeLb:setPosition(180,joinSp:getContentSize().height/4*3-20)
      joinSp:addChild(self.joinTypeLb)
      -- self.joinTypeLb:setColor(G_ColorYellow)

      local conditionStr=""
      if alliance.level_limit and alliance.level_limit>0 then
        conditionStr=conditionStr..getlocal("fightLevel",{alliance.level_limit})
      end
      if alliance.fight_limit and alliance.fight_limit>0 then
        if conditionStr=="" then
          conditionStr=conditionStr..getlocal("alliance_join_condition_value",{FormatNumber(alliance.fight_limit)})
        else
          conditionStr=conditionStr..getlocal("alliance_join_condition_and")..getlocal("alliance_join_condition_value",{FormatNumber(alliance.fight_limit)})
        end
      end
      if conditionStr=="" then
        conditionStr=getlocal("alliance_info_content")
      end
      local strSize=25
      local conditionTitle = GetTTFLabelWrap(getlocal("alliance_join_condition"),G_t4,CCSizeMake(150,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
      conditionTitle:setAnchorPoint(ccp(0,0.5))
      conditionTitle:setPosition(20,joinSp:getContentSize().height/4+10)
      joinSp:addChild(conditionTitle)

      local yOffset = 0
      local apOffsetY = 0.5
      if(G_getCurChoseLanguage() =="de" or G_getCurChoseLanguage() =="nl")then
        yOffset = 25
        apOffsetY = 1
      end

      self.conditionLb = GetTTFLabelWrap(conditionStr,G_t6,CCSizeMake(defaultWidth2,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
      self.conditionLb:setAnchorPoint(ccp(0,apOffsetY))
      self.conditionLb:setPosition(180,joinSp:getContentSize().height/4+10+yOffset)
      joinSp:addChild(self.conditionLb)
      -- self.conditionLb:setColor(G_ColorYellow)




      local function settingHandler()
          PlayEffect(audioCfg.mouseClick)
          local function saveCallback(aid,internalNotice,foreignNotice,joinNeedLv,joinNeedFc,joinType)
              local valueTab={aid=aid,type=joinType,level_limit=joinNeedLv,fight_limit=joinNeedFc,notice=internalNotice,desc=foreignNotice}
              allianceVoApi:setSelfAlliance(valueTab)
              --self.bgLayer:removeFromParentAndCleanup(true)
              --self.bgLayer=nil
              --self:initTabLayer1()
          end
          allianceSmallDialog:allianceSettingsDialog("PanelHeaderPopup.png",CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),true,4,saveCallback,alliance)
      end

      if self.settingsBtn==nil then
          local fontSize = 28
          if G_getCurChoseLanguage()=="de" then
          fontSize = 24
          elseif G_getCurChoseLanguage()=="fr" then
          fontSize = 25
          elseif G_getCurChoseLanguage()=="ru" then
          fontSize = 20
          end

          local item = GetButtonItem("allianceQuitBtn.png","allianceQuitBtn_Down.png","allianceQuitBtn_Down.png",settingHandler,1,getlocal("alliance_scene_setting"),G_t8)
          item:setAnchorPoint(ccp(0.5,0.5))
          self.settingsBtn = CCMenu:createWithItem(item)
          self.settingsBtn:setTouchPriority(-(self.layerNum-1)*20-4)
          cell:addChild(self.settingsBtn)
      end
      
      local function recruitmentHandler()
          if G_checkClickEnable()==false then
                do
                    return
                end
          else
                base.setWaitTime=G_getCurDeviceMillTime()
          end
          PlayEffect(audioCfg.mouseClick)
          local canFlag = allianceVoApi:checkIfCanRecruitment()
          if canFlag == 1 then
              local selfAlliance=allianceVoApi:getSelfAlliance()
              if selfAlliance and selfAlliance.aid then
                  local function sureCallBack()
                      local message={key="alliance_re_msg"..math.random(1,4),param={selfAlliance.name}}
                      local paramTb={functionStr="alre",aid=selfAlliance.aid}
                      chatVoApi:sendSystemMessage(message,paramTb)
                      smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_recruitment_success"),30)
                  end
                  allianceVoApi:setRecritment(sureCallBack)
              end
          else
                if canFlag == 0 then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_recruitment_maxMsg"),30)
                elseif canFlag == -1 then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_sgshape_five_error"),30)
                end
          end
      end

      if self.recruitmentBtn==nil then
          local fontSize = 28
          if G_getCurChoseLanguage()=="de" then
          fontSize = 24
          elseif G_getCurChoseLanguage()=="fr" then
          fontSize = 25
          elseif G_getCurChoseLanguage()=="ru" then
          fontSize = 20
          end

          local item = GetButtonItem("allianceQuitBtn.png","allianceQuitBtn_Down.png","allianceQuitBtn_Down.png",recruitmentHandler,1,getlocal("alliance_recruitment"),G_t8)
          item:setAnchorPoint(ccp(0.5,0.5))
          self.recruitmentBtn = CCMenu:createWithItem(item)
          self.recruitmentBtn:setTouchPriority(-(self.layerNum-1)*20-3)
          cell:addChild(self.recruitmentBtn)
      end

      if self.settingsBtn and self.recruitmentBtn then
          if(G_isIphone5()==true or G_isIphoneX() == true)then 
            self.settingsBtnPosition=ccp(cellWidth/2+120,h - 50)
            self.recruitmentBtnPosition=ccp(cellWidth/2-120,h - 50)
          else
            self.settingsBtnPosition=ccp(cellWidth/2+120,h - 35)
            self.recruitmentBtnPosition=ccp(cellWidth/2-120,h - 35)
          end
          if tostring(alliance.role)=="2" then
              self.recruitmentBtn:setPosition(self.recruitmentBtnPosition)
              self.settingsBtn:setPosition(self.settingsBtnPosition)
          else
            self.recruitmentBtn:setPosition(ccp(3000,0))
            if tostring(alliance.role)=="1" then
                  self.settingsBtn:setPosition(self.settingsBtnPosition.x-120,self.settingsBtnPosition.y)
            else
                  self.settingsBtn:setPosition(ccp(3000,0))
            end
          end
      end

      return cell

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

function allianceExistDialogNew:initBottomBtns()
    local btnBg = CCSprite:createWithSpriteFrameName("newAlliance_btnBg.png")
    btnBg:setAnchorPoint(ccp(0.5,0))
    btnBg:setScaleX((self.bgLayer:getContentSize().width - 30)/btnBg:getContentSize().width)
    btnBg:setPosition(ccp(self.bgLayer:getContentSize().width/2, 30))
    self.bgLayer:addChild(btnBg)

    local oneW = (self.bgLayer:getContentSize().width - 30)/4
    local btnY = 40 + btnBg:getContentSize().height/2
    local startX = 15

    local textSize=25
    if G_getCurChoseLanguage()=="nl" or  G_getCurChoseLanguage()=="de" then
        textSize=22
    end

    --军团成员
    local function memberClick(...)
        self:showAllianceMember(1)
    end

    local memberItem = GetButtonItem("newAlliance_btnMember.png","newAlliance_btnMember_down.png","newAlliance_btnMember_down.png",memberClick,nil,nil,nil);
    memberItem:setAnchorPoint(CCPointMake(0.5,0.5))
    local memberBtn = CCMenu:createWithItem(memberItem)
    memberBtn:setTouchPriority(-(self.layerNum-1)*20-4)
    memberBtn:setAnchorPoint(ccp(0.5,0.5))
    memberBtn:setPosition(ccp(startX+oneW/2, btnY))
    self.bgLayer:addChild(memberBtn)

    local memberLb = GetTTFLabelWrap(getlocal("alliance_member"),G_t4,CCSizeMake(150,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    memberLb:setAnchorPoint(ccp(0.5,0.5))
    memberLb:setPosition(ccp(startX+oneW/2, btnY - 45))
    self.bgLayer:addChild(memberLb)




    --军团活跃
    local function activeClick(...)
        require "luascript/script/game/scene/gamedialog/allianceDialog/allianceActiveDialog"
        local td=allianceActiveDialog:new(self)
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),{getlocal("world_scene_info"),getlocal("alliance_activie_reward")},nil,nil,getlocal("alliance_activie"),true,self.layerNum+1)
        sceneGame:addChild(dialog,self.layerNum+1)
    end
    local activeItem = GetButtonItem("newAlliance_btnActive.png","newAlliance_btnActive_down.png","newAlliance_btnActive_down.png",activeClick,nil,nil,nil);
    activeItem:setAnchorPoint(CCPointMake(0.5,0.5))
    local activeBtn = CCMenu:createWithItem(activeItem)
    activeBtn:setTouchPriority(-(self.layerNum-1)*20-4)
    activeBtn:setAnchorPoint(ccp(0.5,0.5))
    activeBtn:setPosition(ccp(startX+oneW + oneW/2, btnY))
    self.bgLayer:addChild(activeBtn)

    local activeLb = GetTTFLabelWrap(getlocal("alliance_activie"),G_t4,CCSizeMake(150,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    activeLb:setAnchorPoint(ccp(0.5,0.5))
    activeLb:setPosition(ccp(startX+oneW + oneW/2,btnY- 45))
    self.bgLayer:addChild(activeLb)

    --军团功能
    local function functionClick(...)
        require "luascript/script/game/scene/gamedialog/allianceDialogNew/allianceFunctionDialogNew"
        local td=allianceFunctionDialogNew:new(self.layerNum+1,self)
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("alliance_function"),true,self.layerNum+1)
        sceneGame:addChild(dialog,self.layerNum+1)
    end
    local functionItem = GetButtonItem("newAlliance_btnFun.png","newAlliance_btnFun_down.png","newAlliance_btnFun_down.png",functionClick,nil,nil,nil);
    functionItem:setAnchorPoint(CCPointMake(0.5,0.5))
    local functionBtn = CCMenu:createWithItem(functionItem)
    functionBtn:setTouchPriority(-(self.layerNum-1)*20-4)
    functionBtn:setAnchorPoint(ccp(0.5,0.5))
    functionBtn:setPosition(ccp(startX+oneW/2 + oneW * 2, btnY))
    self.bgLayer:addChild(functionBtn)

    local functionLb = GetTTFLabelWrap(getlocal("alliance_function"),G_t4,CCSizeMake(150,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    functionLb:setAnchorPoint(ccp(0.5,0.5))
    functionLb:setPosition(ccp(startX+oneW/2 + oneW * 2, btnY- 45))
    self.bgLayer:addChild(functionLb)

     --军团列表
    local function showListDialog()
        require "luascript/script/game/scene/gamedialog/allianceDialogNew/allianceDialogTab1New"
        local td=allianceDialogTab1New:new(self.layerNum+1,self.searchName)
        local tab
        if base.allianceDomainSwitch == 1 then
            tab = {getlocal("alliance_list_scene_list"),getlocal("allianceDomain_main")}
        end
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tab,nil,nil,getlocal("alliance_list_scene_list"),true,self.layerNum+1)
        sceneGame:addChild(dialog,self.layerNum+1)
    end

    local function listClick(...)
        local function getListHandler(fn,data)
            if base:checkServerData(data)==true then
                showListDialog()
                allianceVoApi:setLastListTime(base.serverTime)
            end
        end
        if allianceVoApi:getNeedGetList() or allianceVoApi:getRankOrGoodNum()==0 then
            socketHelper:allianceList(getListHandler,1)
        else
           showListDialog()
        end
    end
    local listItem = GetButtonItem("newAlliance_btnRank.png","newAlliance_btnRank_down.png","newAlliance_btnRank_down.png",listClick,nil,nil,nil);
    listItem:setAnchorPoint(CCPointMake(0.5,0.5))
    local listBtn = CCMenu:createWithItem(listItem)
    listBtn:setTouchPriority(-(self.layerNum-1)*20-4)
    listBtn:setAnchorPoint(ccp(0.5,0.5))
    listBtn:setPosition(ccp(startX+oneW/2 + oneW * 3, btnY))
    self.bgLayer:addChild(listBtn)

    local listLb = GetTTFLabelWrap(getlocal("alliance_list_scene_list"),G_t4,CCSizeMake(150,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    listLb:setAnchorPoint(ccp(0.5,0.5))
    listLb:setPosition(ccp(startX+oneW/2 + oneW * 3, btnY- 45))
    self.bgLayer:addChild(listLb)

end

function allianceExistDialogNew:showAllianceMember(tabIndex)
    require "luascript/script/game/scene/gamedialog/allianceDialogNew/allianceDialogInfoTabNew"
    local td=allianceDialogInfoTabNew:new(tabIndex,self.layerNum+1,self)
    local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),{getlocal("alliance_scene_member_list"),getlocal("alliance_donate"),getlocal("alliance_info_apply")},nil,nil,getlocal("alliance_member"),true,self.layerNum+1)
    sceneGame:addChild(dialog,self.layerNum+1)
end

function allianceExistDialogNew:tick()
    local alliance=allianceVoApi:getSelfAlliance()
    if alliance then
    
        if self.changeNameItem then

            if tostring(alliance.role)=="2" and string.find(alliance.name,"@")~=nil then
              self.changeNameItem:setEnabled(true)
              self.changeNameItem:setVisible(true)
            else
              self.changeNameItem:setEnabled(false)
              self.changeNameItem:setVisible(false)
            end
        end


        if self.settingsBtn and self.recruitmentBtn then
            if tostring(alliance.role)=="2" then
                self.settingsBtn:setPosition(self.settingsBtnPosition)
                self.recruitmentBtn:setPosition(self.recruitmentBtnPosition)
            else
                self.recruitmentBtn:setPosition(ccp(3000,80))
                if tostring(alliance.role)=="1" then
                    self.settingsBtn:setPosition(self.settingsBtnPosition.x-120,self.settingsBtnPosition.y)
                else
                    self.settingsBtn:setPosition(ccp(3000,80))
                end
            end
        end
        local conditionStr=""
        if alliance.level_limit and alliance.level_limit>0 then
          conditionStr=conditionStr..getlocal("fightLevel",{alliance.level_limit})
        end
        if alliance.fight_limit and alliance.fight_limit>0 then
          if conditionStr=="" then
            conditionStr=conditionStr..getlocal("alliance_join_condition_value",{FormatNumber(alliance.fight_limit)})
          else
            conditionStr=conditionStr..getlocal("alliance_join_condition_and")..getlocal("alliance_join_condition_value",{FormatNumber(alliance.fight_limit)})
          end
        end
        if conditionStr=="" then
          conditionStr=getlocal("alliance_info_content")
        end
        if self.conditionLb then
          self.conditionLb:setString(conditionStr)
        end
        
        local notice = alliance.notice
        if self.notice ~= notice and self.noticeValueLable then
           self.notice = notice
          if notice == nil or string.len(notice) <= 0 then
            notice = getlocal("alliance_noteIfNil")
          end
          self.noticeValueLable:setString(notice)
        end

        if self.joinTypeLb and alliance.type then
          self.joinTypeLb:setString(getlocal("alliance_apply"..alliance.type))
        end
        if self.myAllianceLv then
          self.myAllianceLv:setString(getlocal("fightLevel",{alliance.level}))
        end
        if self.myAllianceName then
          self.myAllianceName:setString(alliance.name)
        end
        if self.myAllianceLeader then
          self.myAllianceLeader:setString(getlocal("alliance_info_leader",{G_getShowNameForGm(alliance.leaderId,alliance.leaderName)}))
        end
        if self.myAllianceAttack then
          self.myAllianceAttack:setString(FormatNumber(alliance.fight))
        end

        local memberNum=0
        local memberTab=allianceMemberVoApi:getMemberTab()
        if memberTab then
          memberNum=SizeOfTable(memberTab)
        end
        local amaxnum=playerCfg["allianceMember"][alliance.level]
        if self.myAllianceNum then
          self.myAllianceNum:setString(getlocal("scheduleChapter",{memberNum,amaxnum}))
        end
        if self.myAlliancePoint then
          self.myAlliancePoint:setString(FormatNumber(alliance.point))
        end
        if self.myAllianceRank then
          self.myAllianceRank:setString(FormatNumber(alliance.rank))
        end
    end
end

function allianceExistDialogNew:dispose()
   -- CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("boatImage/pressedPkg/newUI_image/newAllianceImage.plist")
   -- CCTextureCache:sharedTextureCache():removeTextureForKey("boatImage/pressedPkg/newUI_image/newAllianceImage.pvr.ccz")
   G_rp("boatImage/pressedPkg/newUI_image/newAllianceImage")
    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/allianceActiveImage.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/allianceActiveImage.pvr.ccz")
    allianceVoApi:setPage(1)
    self.searchName = nil
    self=nil
    --清空全局公会板子表
    G_AllianceDialogTb=nil
    G_AllianceDialogTb={}
    if G_WeakTb.allianceDialog then
        G_WeakTb.allianceDialog=nil
    end
end




