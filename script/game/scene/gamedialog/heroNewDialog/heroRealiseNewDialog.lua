
heroRealiseNewDialog=smallDialog:new()

function heroRealiseNewDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.useMedalBtn=nil
    self.skillList=nil
    self.skillNum=0
    self.useMedal = false
    return nc
end

function heroRealiseNewDialog:init(heroVo,layerNum,parent)
    self.layerNum=layerNum
    self.heroVo=heroVo
    self.parent=parent

    local function touchHander()
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("PanelHeaderPopup.png",CCRect(168, 86, 10, 10),touchHander)
    self.dialogLayer=CCLayer:create()
    self.dialogLayer:setBSwallowsTouches(true);
    self.bgLayer=dialogBg
    self.bgSize=CCSizeMake(540,814)
    self.bgLayer:setContentSize(self.bgSize)
    self:show()
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))

    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)

    local visibleSizeHeight = self.bgLayer:getContentSize().height
    local visibleSizeWidth = self.bgLayer:getContentSize().width

    -- 背景遮罩
    local function touchLuaSpr()  
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1);
    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
    
    self:refreshUI()
end

function heroRealiseNewDialog:refreshUI()
    self:updateSkillList()
    self.bgLayer:removeAllChildrenWithCleanup(true)
    self:initCommon()

    self:initLayer()
    self:initTableView()
end

function heroRealiseNewDialog:initCommon()
    local visibleSizeHeight = self.bgLayer:getContentSize().height
    local visibleSizeWidth = self.bgLayer:getContentSize().width

    local function touchHander()
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("PanelHeaderPopup.png",CCRect(168, 86, 10, 10),touchHander)
    dialogBg:setContentSize(self.bgSize)
    dialogBg:setPosition(self.dialogLayer:getPositionX()+self.bgSize.width/2,self.dialogLayer:getPositionY()+self.bgSize.height/2)
    self.bgLayer:addChild(dialogBg)

    -- 关闭按钮
    local function close()
        PlayEffect(audioCfg.mouseClick)
        if closeCallBack then
           closeCallBack()
        end
        
        return self:close()
    end
    local closeBtnItem = GetButtonItem("closeBtn.png","closeBtn_Down.png","closeBtn_Down.png",close,nil,nil,nil);
    closeBtnItem:setPosition(0,0)
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-4)
    self.closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width,self.bgSize.height-closeBtnItem:getContentSize().height))
    self.bgLayer:addChild(self.closeBtn)

    -- 标题
    local titleLb=GetTTFLabel(getlocal("newhero_realise_title"),30)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.bgSize.width/2,self.bgSize.height-titleLb:getContentSize().height/2-25))
    self.bgLayer:addChild(titleLb,2)

    -- 背景
    local function cellClick()    
    end
    local capInSet = CCRect(20, 20, 10, 10);
    local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("hero_new_trial_down_bg.png",CCRect(5, 5, 605-5, 264-5),cellClick)
    backSprie:setContentSize(CCSizeMake(485,255))
    backSprie:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height-96))
    backSprie:setIsSallow(false)
    backSprie:setTouchPriority(-(self.layerNum-1)*20-1)
    self.bgLayer:addChild(backSprie)
    backSprie:setAnchorPoint(ccp(0.5,1))

    -- 背景
    local function cellClick()    
    end
    local capInSet = CCRect(20, 20, 10, 10);
    local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("hero_new_trial_down_bg.png",CCRect(5, 5, 605-5, 264-5),cellClick)
    backSprie:setContentSize(CCSizeMake(490,308))
    backSprie:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height-360))
    backSprie:setIsSallow(false)
    backSprie:setTouchPriority(-(self.layerNum-1)*20-1)
    self.bgLayer:addChild(backSprie)
    backSprie:setAnchorPoint(ccp(0.5,1))

    local midTitleBg=CCSprite:createWithSpriteFrameName("hero_new_info_title_bg.png")
    midTitleBg:setAnchorPoint(ccp(0.5,1))
    midTitleBg:setPosition(ccp(visibleSizeWidth/2,visibleSizeHeight-360))
    self.bgLayer:addChild(midTitleBg)

    local midTitleLb=GetTTFLabel(getlocal("newhero_realise_mid_title"),20)
    midTitleLb:setAnchorPoint(ccp(0.5,0.5))
    midTitleLb:setPosition(ccp(visibleSizeWidth/2,visibleSizeHeight-384))
    self.bgLayer:addChild(midTitleLb)
    midTitleLb:setColor(ccc3(101,227,254))
end

function heroRealiseNewDialog:updateSkillList()
    self.heroVo=G_clone(heroVoApi:getHeroByHid(self.heroVo.hid))
    self.skillList={}
    self.skillList=G_clone(heroVoApi:getHonorSkillList(self.heroVo.hid))
end
function heroRealiseNewDialog:getSkillList()
    if self.skillList==nil then
        self:updateSkillList()
    end
    return self.skillList
end

function heroRealiseNewDialog:initLayer()
    local visibleSizeHeight = self.bgLayer:getContentSize().height
    local visibleSizeWidth = self.bgLayer:getContentSize().width

    -- 英雄图标
    local heroIcon = heroVoApi:getHeroIcon(self.heroVo.hid,self.heroVo.productOrder)
    heroIcon:setPosition(ccp(145,visibleSizeHeight-157))
    heroIcon:setTag(201)
    self.bgLayer:addChild(heroIcon)
    heroIcon:setScale(95/heroIcon:getContentSize().width)

    local function itemTouch( ... )
        if G_checkClickEnable()==false then
            return
        end
        PlayEffect(audioCfg.mouseClick)

        local propName=""
        local pCfg=propCfg[heroCfg.getSkillItem]
        if pCfg and pCfg.name then
            propName=getlocal(pCfg.name)
        end
        local tabStr={"\n",getlocal("hero_honor_info_tip_3",{propName,propName}),"\n",getlocal("hero_honor_info_tip_2"),"\n",getlocal("hero_honor_info_tip_1"),"\n"}
        local tabColor={nil,G_ColorYellowPro,nil,G_ColorYellowPro,nil,G_ColorYellowPro,nil}
        local td=smallDialog:new()
        local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,tabColor)
        sceneGame:addChild(dialog,self.layerNum+1) 
    end 
    -- 添加英雄信息按钮
    local heroInfoItem = GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",itemTouch,11,nil,nil)
    local menu = CCMenu:createWithItem(heroInfoItem)
    menu:setPosition(ccp(460,visibleSizeHeight-140))
    menu:setTouchPriority(-(self.layerNum-1)*20-4)
    self.bgLayer:addChild(menu)
    
    local lbx=230
    local qualityLevel,qualityStr,qualityLevelColor=heroVoApi:getQualityLevel(self.heroVo.realiseNum)
    local skillMaxLevel,isLevelMax=heroVoApi:getSkillMaxLevel(self.heroVo.hid)
    local color=heroVoApi:getHeroColor(self.heroVo.productOrder)
    local skillLevelStr=getlocal("hero_honor_skill_level",{skillMaxLevel})
    local skillLevelColor=G_ColorWhite
    if(qualityLevel>=#heroFeatCfg.aptitude - 1)then
        qualityStr=qualityStr..getlocal("hero_honor_level_max")
    end
    if isLevelMax==true then
        skillLevelStr=skillLevelStr..getlocal("hero_honor_level_max")
        skillLevelColor=ccc3(226,57,57)
    end
    local fsize=20
    if G_isLongLanguage() then
        fsize=16
    end
    -- 英雄信息
    local lbTB={
        {str=getlocal(heroListCfg[self.heroVo.hid].heroName),size=20,pos={lbx,visibleSizeHeight-133},aPos={0,0.5},color=color,tag=101},
        {str=getlocal("hero_honor_quality_level",{qualityStr}),size=fsize,pos={lbx,visibleSizeHeight-168},aPos={0,0.5},color=qualityLevelColor,tag=102,lbWidth=300},
        {str=skillLevelStr,size=fsize,pos={lbx,visibleSizeHeight-200},aPos={0,0.5},color=skillLevelColor,tag=103,lbWidth=380},
    }
    for k,v in pairs(lbTB) do
        -- v.str="啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊"
        local strLb=GetTTFLabel(v.str,v.size)
        if v.lbWidth then
            strLb=GetTTFLabelWrap(v.str,v.size,CCSizeMake(v.lbWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        end
        if v.aPos then
            strLb:setAnchorPoint(ccp(v.aPos[1],v.aPos[2]))
        end
        if v.color then
            strLb:setColor(v.color)
        end
        strLb:setPosition(ccp(v.pos[1],v.pos[2]))
        self.bgLayer:addChild(strLb)
        if v.tag~=nil then
            strLb:setTag(v.tag)
        end
    end

    local lineSp=CCSprite:createWithSpriteFrameName("LineCross.png");
    lineSp:setAnchorPoint(ccp(0.5,0.5));
    lineSp:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height-234));
    self.bgLayer:addChild(lineSp,1)

    local gemCost=heroVoApi:getGemCost(self.heroVo.hid)
    local propItem=heroVoApi:getPropItem(self.heroVo.hid)
    local propNum=0
    local hasPropNum=0
    local propName=""
    local pid
    if propItem and propItem.num and propItem.key then
        propNum=propItem.num
        pid=(tonumber(propItem.key) or tonumber(RemoveFirstChar(propItem.key)))
        propName=propItem.name
    end
    if pid then
        hasPropNum=bagVoApi:getItemNumId(pid)
    end
    -- 领悟按钮
    local function callBack()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local gemCost1=heroVoApi:getGemCost(self.heroVo.hid)
        local index=self.useMedalBtn:getSelectedIndex()
        if index==0 then
            if(gemCost1>playerVoApi:getGems())then
                GemsNotEnoughDialog(nil,nil,gemCost1 - playerVoApi:getGems(),self.layerNum+1,gemCost1)
                do return end
            end
        else
            local hNum=bagVoApi:getItemNumId(pid)
            if hNum==0 or hNum<propNum then
                smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("activity_newTech_pNotEnought"),nil,self.layerNum+1)
                do return end
            end
        end

        local hid=self.heroVo.hid
        local function heroApperceptionCallback(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                if index==0 then
                    playerVoApi:setGems(playerVoApi:getGems()-gemCost1)
                else
                    -- bagVoApi:useItemNumId(pid,propNum)
                    if self.propNumLb then
                        local hasNum=bagVoApi:getItemNumId(pid)
                        local pStr=getlocal("hero_honor_has_prop",{hasNum})
                        self.propNumLb:setString(pStr)
                    end
                end

                if sData.data and sData.data.newskill then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("hero_honor_realise_success"),30)
                    local skillList=sData.data.newskill
                    heroVoApi:realiseSkillUpdate(hid,skillList)
                    -- self:updateSkillList()
                    self:refresh()
                end
                self:refreshUI()
            end
        end
        local type=1
        if index==1 then
            type=2
        end
        socketHelper:heroApperception(hid,type,heroApperceptionCallback)
    end
    local heroStr = getlocal("hero_honor_realise")
    local realiseItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",callBack,nil,heroStr,25)
    local realiseBtn=CCMenu:createWithItem(realiseItem)
    realiseBtn:setTouchPriority(-(self.layerNum-1)*20-4)
    realiseBtn:setAnchorPoint(ccp(1,0.5))
    realiseBtn:setPosition(ccp(self.bgLayer:getContentSize().width/2,55))
    realiseBtn:setTag(202)
    self.bgLayer:addChild(realiseBtn)

    local gemNum=gemCost
    self.gemLb=GetTTFLabel(gemNum,20)
    self.gemLb:setAnchorPoint(ccp(0.5,0.5))
    self.gemLb:setPosition(ccp(self.bgLayer:getContentSize().width/2-20-110,self.bgLayer:getContentSize().height-760))
    self.bgLayer:addChild(self.gemLb,2)
    local gemSp=CCSprite:createWithSpriteFrameName("IconGold.png")
    gemSp:setAnchorPoint(ccp(0.5,0.5))
    gemSp:setPosition(ccp(self.bgLayer:getContentSize().width/2+10-110,self.bgLayer:getContentSize().height-760))
    self.bgLayer:addChild(gemSp,2)
    -- gemSp:setScale(1.5)

    self.propLb=GetTTFLabel(propNum,20)
    self.propLb:setAnchorPoint(ccp(0.5,0.5))
    self.propLb:setPosition(ccp(self.bgLayer:getContentSize().width/2-20-110,self.bgLayer:getContentSize().height-760))
    self.bgLayer:addChild(self.propLb,2)
    self.propLb:setVisible(false)
    local propSp=CCSprite:createWithSpriteFrameName("icon_866.png")
    propSp:setAnchorPoint(ccp(0.5,0.5))
    propSp:setPosition(ccp(self.bgLayer:getContentSize().width/2+10-110,self.bgLayer:getContentSize().height-760))
    self.bgLayer:addChild(propSp,2)
    propSp:setVisible(false)
    propSp:setScale(0.6)

    local pStr=getlocal("hero_honor_has_prop",{hasPropNum})
    -- pStr="啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊"
    -- self.propNumLb=GetTTFLabel(pStr,25)
    self.propNumLb=GetTTFLabelWrap(pStr,20,CCSizeMake(self.bgLayer:getContentSize().width/2-100,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    self.propNumLb:setAnchorPoint(ccp(0,1))
    self.propNumLb:setPosition(ccp(self.bgLayer:getContentSize().width/2+80,self.bgLayer:getContentSize().height-700+13))
    self.bgLayer:addChild(self.propNumLb,2)
    self.propNumLb:setVisible(true)

    -- 是否使用铁十字勋章选项
    local function changeHandler()
        local index=self.useMedalBtn:getSelectedIndex()
        if index==0 then
            self.useMedal = false
            if self.gemLb then
                self.gemLb:setVisible(true)
            end
            if gemSp then
                gemSp:setVisible(true)
            end
            if self.propLb then
                self.propLb:setVisible(false)
            end
            if propSp then
                propSp:setVisible(false)
            end
            if self.propNumLb then
                self.propNumLb:setVisible(true)
            end
        else
            self.useMedal = true
            if self.gemLb then
                self.gemLb:setVisible(false)
            end
            if gemSp then
                gemSp:setVisible(false)
            end
            if self.propLb then
                self.propLb:setVisible(true)
            end
            if propSp then
                propSp:setVisible(true)
            end
            if self.propNumLb then
                self.propNumLb:setVisible(true)
            end
        end
    end
    local tabBtn=CCMenu:create()
    local selectSp1 = CCSprite:createWithSpriteFrameName("LegionCheckBtnUn.png")
    local selectSp2 = CCSprite:createWithSpriteFrameName("LegionCheckBtnUn.png")
    local menuItemSp1 = CCMenuItemSprite:create(selectSp1,selectSp2)
    local selectSp3 = CCSprite:createWithSpriteFrameName("LegionCheckBtn.png")
    local selectSp4 = CCSprite:createWithSpriteFrameName("LegionCheckBtn.png")
    local menuItemSp2 = CCMenuItemSprite:create(selectSp3,selectSp4)
    self.useMedalBtn = CCMenuItemToggle:create(menuItemSp1)
    self.useMedalBtn:addSubItem(menuItemSp2)
    self.useMedalBtn:setAnchorPoint(CCPointMake(0,0.5))
    self.useMedalBtn:setPosition(0,0)
    self.useMedalBtn:registerScriptTapHandler(changeHandler)
    -- self.useMedalBtn:setSelectedIndex(0)
    tabBtn:addChild(self.useMedalBtn)
    self.useMedalBtn:setScale(0.8)
    tabBtn:setPosition(ccp(self.bgLayer:getContentSize().width/2-120-10,self.bgLayer:getContentSize().height-700))
    tabBtn:setTouchPriority(-(self.layerNum-1)*20-5)
    self.bgLayer:addChild(tabBtn,2)

    if self.useMedal==false then
        propSp:setVisible(false)
        self.propLb:setVisible(false)
        gemSp:setVisible(true)
        self.gemLb:setVisible(true)
        self.useMedalBtn:setSelectedIndex(0)
    else
        propSp:setVisible(true)
        self.propLb:setVisible(true)
        gemSp:setVisible(false)
        self.gemLb:setVisible(false)
        self.useMedalBtn:setSelectedIndex(1)
    end

    local useLb=GetTTFLabelWrap(getlocal("hero_honor_use_medal"),20,CCSizeMake(200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    useLb:setAnchorPoint(ccp(0,0.5))
    useLb:setPosition(ccp(self.bgLayer:getContentSize().width/2-120+40,self.bgLayer:getContentSize().height-700))
    self.bgLayer:addChild(useLb,2)
end

--设置对话框里的tableView
function heroRealiseNewDialog:initTableView()
    -- self.panelLineBg:setContentSize(CCSizeMake(visibleSizeWidth-20, visibleSizeHeight - 100))
    -- self.panelLineBg:setPosition(ccp(visibleSizeWidth/2, self.bgLayer:getContentSize().height/2-36))
    local visibleSizeHeight = self.bgLayer:getContentSize().height
    local visibleSizeWidth = self.bgLayer:getContentSize().width

    local skillList=self:getSkillList()
    self.skillNum=SizeOfTable(skillList)
    -- self:initLayer()

    local function callBack1(...)
        return self:eventHandler1(...)
    end
    local hd= LuaEventHandler:createHandler(callBack1)
    self.tv1=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(464,110),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv1:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv1:setPosition(ccp(35,visibleSizeHeight-346))
    self.bgLayer:addChild(self.tv1)
    self.tv1:setMaxDisToBottomOrTop(120)

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(464,250),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(35,visibleSizeHeight-660-10))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)
end

function heroRealiseNewDialog:eventHandler1(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return 1
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize=CCSizeMake(400,110)
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local visibleSizeHeight = self.bgLayer:getContentSize().height
        local visibleSizeWidth = self.bgLayer:getContentSize().width

        local rect = CCRect(0, 0, 50, 50);
        local capInSet = CCRect(20, 20, 10, 10);
        local function cellClick(hd,fn,idx)

        end
        local hei=110
        local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("hero_new_trial_down_bg.png",CCRect(5, 5, 605-5, 264-5),cellClick)
        backSprie:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-50, hei))
        backSprie:ignoreAnchorPointForPosition(false);
        backSprie:setAnchorPoint(ccp(0,0));
        backSprie:setTag(1000+idx)
        backSprie:setIsSallow(false)
        backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
        cell:addChild(backSprie,1)
        backSprie:setOpacity(0)

        local hid=self.heroVo.hid
        local skillList=self:getSkillList()
        local sid=skillList[idx+1][1]
        local skillLevel=skillList[idx+1][2]
        local nameStr,addStr= heroVoApi:getSkillIconBySid(sid)
        -- 图标
        local icon = CCSprite:createWithSpriteFrameName(nameStr)
        icon:setAnchorPoint(ccp(0,0.5))
        icon:setPosition(ccp(10,backSprie:getContentSize().height/2))
        backSprie:addChild(icon)
        icon:setScale(90/icon:getContentSize().width)
        if addStr ~= nil then
            local addIcon = CCSprite:createWithSpriteFrameName(addStr)
            addIcon:setAnchorPoint(ccp(1,0))
            addIcon:setPosition(ccp(icon:getContentSize().width -2,2))
            icon:addChild(addIcon)
        end

        local lvStr,value,isMax = heroVoApi:getHeroHonorSkillLvAndValue(self.heroVo.hid,sid,self.heroVo.productOrder)
        local color=G_ColorWhite
        if skillLevel then
            color=heroVoApi:getSkillColorByLv(skillLevel)
        end
        local fsize=20
        if G_isLongLanguage() then
            fsize=18
        end
        local lbTB={
            {str=getlocal(heroSkillCfg[sid].name)..lvStr,size=fsize,pos={120,backSprie:getContentSize().height-20},aPos={0,0.5},color=color},
            {str=getlocal(heroSkillCfg[sid].des,{value}),size=fsize-2,pos={120,backSprie:getContentSize().height-40},aPos={0,1},},
        }

        for k,v in pairs(lbTB) do
            local strLb=GetTTFLabelWrap(v.str,v.size,CCSizeMake(350,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
            if v.aPos then
                strLb:setAnchorPoint(ccp(v.aPos[1],v.aPos[2]))
            end
            if v.color then
                strLb:setColor(v.color)
            end
            strLb:setPosition(ccp(v.pos[1],v.pos[2]-8))
            backSprie:addChild(strLb)
        end

        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then

    end
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function heroRealiseNewDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        local skillList=self:getSkillList()
        return SizeOfTable(skillList)-1
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize=CCSizeMake(400,120)
        if G_isLongLanguage() then
            tmpSize=CCSizeMake(400,150)
        end
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        idx = idx + 1
        local visibleSizeHeight = self.bgLayer:getContentSize().height
        local visibleSizeWidth = self.bgLayer:getContentSize().width

        local rect = CCRect(0, 0, 50, 50);
        local capInSet = CCRect(20, 20, 10, 10);
        local function cellClick(hd,fn,idx)

        end
        local hei=120
        if G_isLongLanguage() then
            hei=150
        end
        local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("hero_new_trial_down_bg.png",CCRect(5, 5, 605-5, 264-5),cellClick)
        backSprie:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-50, hei))
        backSprie:ignoreAnchorPointForPosition(false);
        backSprie:setAnchorPoint(ccp(0,0));
        backSprie:setTag(1000+idx)
        backSprie:setIsSallow(false)
        backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
        cell:addChild(backSprie,1)
        backSprie:setOpacity(0)

        if(idx==2)then
            local lineSp=CCSprite:createWithSpriteFrameName("LineCross.png");
            lineSp:setAnchorPoint(ccp(0.5,0.5));
            lineSp:setPosition(ccp(self.bgLayer:getContentSize().width/2,backSprie:getContentSize().height));
            cell:addChild(lineSp,1)
        end

        local hid=self.heroVo.hid
        local skillList=self:getSkillList()
        local sid=skillList[idx+1][1]
        local skillLevel=skillList[idx+1][2]
        local nameStr,addStr= heroVoApi:getSkillIconBySid(sid)
        -- 图标
        local icon = CCSprite:createWithSpriteFrameName(nameStr)
        icon:setAnchorPoint(ccp(0,0.5))
        icon:setPosition(ccp(10,backSprie:getContentSize().height/2))
        backSprie:addChild(icon)
        icon:setScale(90/icon:getContentSize().width)
        if addStr ~= nil then
            local addIcon = CCSprite:createWithSpriteFrameName(addStr)
            addIcon:setAnchorPoint(ccp(1,0))
            addIcon:setPosition(ccp(icon:getContentSize().width -2,2))
            icon:addChild(addIcon)
        end

        if idx>0 then 
            local function touch1( ... )
                if self.tv:getIsScrolled()==true then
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
                PlayEffect(audioCfg.mouseClick)

                local skillList1=self:getSkillList()
                local oldSid=skillList1[1][1]
                local oldSkillLevel=skillList[1][2]
                local oldNameStr=getlocal(heroSkillCfg[oldSid].name)
                local function onConfirm()
                    local function heroUseskillCallback(fn,data)
                        local ret,sData=base:checkServerData(data)
                        if ret==true then
                            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("hero_honor_change_success"),30)
                            self:refreshUI()

                            if self.parent and self.parent.refreshUI then
                                self.parent:refreshUI()
                            end
                        end
                    end
                    local sidIndex=heroVoApi:getHonorSidIndex(hid,sid)
                    if sidIndex and sidIndex>0 then
                        socketHelper:heroUseskill(hid,sidIndex,heroUseskillCallback)
                    end
                end
                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),getlocal("hero_honor_change_skill_desc",{getlocal(heroSkillCfg[sid].name),skillLevel,oldNameStr,oldSkillLevel}),nil,self.layerNum+1)
            end
            local menuItem1 = GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",touch1,10,getlocal("hero_honor_change"),25)
            menuItem1:setScale(0.6)
            local menu1 = CCMenu:createWithItem(menuItem1);
            menu1:setPosition(ccp(backSprie:getContentSize().width-65-10,backSprie:getContentSize().height/2));
            menu1:setTouchPriority(-(self.layerNum-1)*20-2);
            backSprie:addChild(menu1,3);
        end


        if idx+1>self.heroVo.productOrder then
            local function touchLuaSpr( ... )

            end
            local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr);
            touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-1)
            local rect=CCSizeMake(backSprie:getContentSize().width,backSprie:getContentSize().height)
            touchDialogBg:setContentSize(rect)
            touchDialogBg:setOpacity(200)
            touchDialogBg:setPosition(getCenterPoint(backSprie))
            backSprie:addChild(touchDialogBg,4)


            local unlockDesc=GetTTFLabelWrap(getlocal("starUnlock",{idx+1}),28,CCSizeMake(visibleSizeWidth-100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            unlockDesc:setColor(G_ColorRed)
            unlockDesc:setPosition(ccp((visibleSizeWidth-60)/2,backSprie:getContentSize().height/2))
            backSprie:addChild(unlockDesc,3)

            local titleBg=LuaCCScale9Sprite:createWithSpriteFrameName("allianceHeaderBg.png",CCRect(20, 20, 10, 10),function ()end)
            titleBg:setContentSize(CCSizeMake(titleBg:getContentSize().width,unlockDesc:getContentSize().height+10))
            titleBg:setScaleX((visibleSizeWidth-60)/titleBg:getContentSize().width)
            titleBg:setPosition(ccp((visibleSizeWidth-60)/2,backSprie:getContentSize().height/2))
            backSprie:addChild(titleBg,2)
        end

        local lvStr,value,isMax = heroVoApi:getHeroHonorSkillLvAndValue(self.heroVo.hid,sid,self.heroVo.productOrder)
        local color=G_ColorWhite
        if skillLevel then
            color=heroVoApi:getSkillColorByLv(skillLevel)
        end
        local fsize=20
        local yOffset = 0
        if(G_getCurChoseLanguage()=="ru")then
            fsize=18
        elseif G_isLongLanguage() then
            fsize=18
            yOffset = 10
        end
        local lbTB={
            {str=getlocal(heroSkillCfg[sid].name)..lvStr,size=fsize,pos={120,backSprie:getContentSize().height-10},aPos={0,0.5},color=color,textSize=CCSizeMake(350,0)},
            {str=getlocal(heroSkillCfg[sid].des,{value}),size=fsize-2,pos={120,backSprie:getContentSize().height-30+yOffset},aPos={0,1},textSize=CCSizeMake(240,0)},
        }

        for k,v in pairs(lbTB) do
            local strLb=GetTTFLabelWrap(v.str,v.size,v.textSize,kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
            if v.aPos then
                strLb:setAnchorPoint(ccp(v.aPos[1],v.aPos[2]))
            end
            if v.color then
                strLb:setColor(v.color)
            end
            strLb:setPosition(ccp(v.pos[1],v.pos[2]-8))
            backSprie:addChild(strLb)
        end
        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then

    end
end

function heroRealiseNewDialog:refresh()
    self.heroVo=heroVoApi:getHeroByHid(self.heroVo.hid)
    self:updateSkillList()

    local qualityLevel,qualityStr,color=heroVoApi:getQualityLevel(self.heroVo.realiseNum)
    if(qualityLevel>=#heroFeatCfg.aptitude - 1)then
        qualityStr=qualityStr..getlocal("hero_honor_level_max")
    end
    local skillMaxLevel,isLevelMax=heroVoApi:getSkillMaxLevel(self.heroVo.hid)

    local quilityLvLb=self.bgLayer:getChildByTag(102)
    if quilityLvLb then
        quilityLvLb=tolua.cast(quilityLvLb,"CCLabelTTF")
        quilityLvLb:setString(getlocal("hero_honor_quality_level",{qualityStr}))
        quilityLvLb:setColor(color)
    end
    local maxSkillLvLb=self.bgLayer:getChildByTag(103)
    if maxSkillLvLb then
        maxSkillLvLb=tolua.cast(maxSkillLvLb,"CCLabelTTF")
        local skillLevelStr=getlocal("hero_honor_skill_level",{skillMaxLevel})
        if isLevelMax==true then
            skillLevelStr=skillLevelStr..getlocal("hero_honor_level_max")
            maxSkillLvLb:setColor(G_ColorYellowPro)
        end
        maxSkillLvLb:setString(skillLevelStr)
    end
    
    local propItem=heroVoApi:getPropItem(self.heroVo.hid)
    local propNum=0
    local hasPropNum=0
    local propName=""
    local pid
    if propItem and propItem.num and propItem.key then
        propNum=propItem.num
        pid=(tonumber(propItem.key) or tonumber(RemoveFirstChar(propItem.key)))
        propName=propItem.name
    end
    if pid then
        hasPropNum=bagVoApi:getItemNumId(pid)
    end
    -- if self.propLb then
    --     self.propLb:setString(propNum)
    -- end
    if self.propNumLb then
        local pStr=getlocal("hero_honor_has_prop",{hasPropNum})
        self.propNumLb:setString(pStr)
    end

    if self.gemLb then
        local gemCost=heroVoApi:getGemCost(self.heroVo.hid)
        self.gemLb:setString(gemCost)
    end

    if self.tv then
        -- local skillList=self:getSkillList()
        -- if self.skillNum~=SizeOfTable(skillList) then
            -- self.tv:reloadData()
            -- self.skillNum=SizeOfTable(skillList)
        -- else
            local recordPoint=self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)
        -- end
    end

    if self.tv1 then
        -- local skillList=self:getSkillList()
        -- self.skillNum=SizeOfTable(skillList)
        self.tv1:reloadData()
    end
end

--用户处理特殊需求,没有可以不写此方法
function heroRealiseNewDialog:doUserHandler()

end

function heroRealiseNewDialog:tick()
    print("11",self.gemLb:isVisible())
end

function heroRealiseNewDialog:dispose()
    self.layerNum=nil
    self.heroVo=nil
    self.useMedalBtn=nil
    self.skillList=nil
    self.skillNum=0
    self.useMedal = false
    self=nil
end




