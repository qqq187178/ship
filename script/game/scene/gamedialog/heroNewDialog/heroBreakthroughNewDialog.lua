
heroBreakthroughNewDialog=smallDialog:new()

function heroBreakthroughNewDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.leftBtn=nil
    self.expandIdx={}
    -- self.layerNum=layerNum
    -- self.heroVo=heroVo
    -- self.parent=parent
    return nc
end

function heroBreakthroughNewDialog:init(vo,layerNum,parent)
    self.layerNum=layerNum
    self.isTouch=false
    self.isUseAmi=true
    self.heroVo=vo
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
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
    self.closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width,self.bgSize.height-closeBtnItem:getContentSize().height))
    self.bgLayer:addChild(self.closeBtn)

    -- 标题
    local titleLb=GetTTFLabel(getlocal("hero_honor_doHonor"),30)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.bgSize.width/2,self.bgSize.height-titleLb:getContentSize().height/2-25))
    dialogBg:addChild(titleLb,2)
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)

    -- 背景
    local function cellClick()    
    end
    local capInSet = CCRect(20, 20, 10, 10);
    local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("hero_new_trial_down_bg.png",CCRect(5, 5, 605-5, 264-5),cellClick)
    backSprie:setContentSize(CCSizeMake(486, 590))
    backSprie:setPosition(ccp(dialogBg:getContentSize().width/2,self.bgLayer:getContentSize().height-95))
    backSprie:setIsSallow(false)
    backSprie:setTouchPriority(-(self.layerNum-1)*20-1)
    dialogBg:addChild(backSprie)
    backSprie:setAnchorPoint(ccp(0.5,1))

    self:initLayer()
end

function heroBreakthroughNewDialog:initLayer()

    local visibleSizeHeight = self.bgLayer:getContentSize().height
    local visibleSizeWidth = self.bgLayer:getContentSize().width
    
    local addY = 190
    local heroIcon = heroVoApi:getHeroIcon(self.heroVo.hid,self.heroVo.productOrder)
    heroIcon:setPosition(ccp(160,visibleSizeHeight-addY))
    self.bgLayer:addChild(heroIcon)
    heroIcon:setScale(95/heroIcon:getContentSize().width)

    local arrow = CCSprite:createWithSpriteFrameName("hero_new_break_through_arrow.png")
    -- arrow:setFlipX(true)
    --arrow:setAnchorPoint(ccp(0,0.5))
    arrow:setPosition(ccp(visibleSizeWidth/2,visibleSizeHeight-addY))
    self.bgLayer:addChild(arrow)

    local heroIcon = heroVoApi:getHeroIcon(self.heroVo.hid,self.heroVo.productOrder+1)
    heroIcon:setPosition(ccp(385,visibleSizeHeight-addY))
    self.bgLayer:addChild(heroIcon)
    heroIcon:setScale(95/heroIcon:getContentSize().width)
  
    local function cellClick( ... )
    end
    local rewardBg=LuaCCScale9Sprite:createWithSpriteFrameName("RegistrationAwardsBox.png",CCRect(40, 40, 1, 1),cellClick)
    rewardBg:setContentSize(CCSizeMake(440,80))
    rewardBg:ignoreAnchorPointForPosition(false)
    self.bgLayer:addChild(rewardBg)
    rewardBg:setPosition(ccp(self.bgLayer:getContentSize().width/2,visibleSizeHeight-370))
    rewardBg:setVisible(false)

    local strLb=GetTTFLabel(getlocal("newGetSkill"),20)
    strLb:setAnchorPoint(ccp(0,0.5))
    -- strLb:setColor(G_ColorYellow)
    strLb:setPosition(ccp(70,visibleSizeHeight-370))
    self.bgLayer:addChild(strLb)

    local sid = heroListCfg[self.heroVo.hid].skills[self.heroVo.productOrder+1][1]
    local iconStr,addStr= heroVoApi:getSkillIconBySid(sid)
    local iconSkill = CCSprite:createWithSpriteFrameName(iconStr)
    iconSkill:setAnchorPoint(ccp(0,0.5))
    iconSkill:setPosition(ccp(200-20,strLb:getContentSize().height/2))
    iconSkill:setFlipX(true)
    strLb:addChild(iconSkill)
    iconSkill:setScale(75/heroIcon:getContentSize().width)
    if addStr ~= nil then
        local addIcon = CCSprite:createWithSpriteFrameName(addStr)
        addIcon:setAnchorPoint(ccp(1,0))
        addIcon:setPosition(ccp(arrow:getContentSize().width -2,2))
        iconSkill:addChild(addIcon)
    end

    -- 技能名字
    local sid = heroListCfg[self.heroVo.hid].skills[self.heroVo.productOrder+1][1]
    local sNameLb=GetTTFLabelWrap(getlocal(heroSkillCfg[sid].name),20,CCSizeMake(200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    sNameLb:setAnchorPoint(ccp(0,0.5))
    -- sNameLb:setColor(G_ColorYellow)
    sNameLb:setPosition(ccp(400-50,visibleSizeHeight-370))
    self.bgLayer:addChild(sNameLb)
  
    local levelStr =heroCfg.throuhHeroLevel[self.heroVo.productOrder].."/"..G_LV()..heroCfg.heroLevel[self.heroVo.productOrder+1]
    if self.heroVo.level<heroCfg.throuhHeroLevel[self.heroVo.productOrder] then
        levelStr=self.heroVo.level.."/"..G_LV()..heroCfg.heroLevel[self.heroVo.productOrder+1]
    end

    local color1=heroVoApi:getHeroColor(self.heroVo.productOrder)
    local color2=heroVoApi:getHeroColor(self.heroVo.productOrder+1)
    --UI
    local lbTB={
        {str=G_LV()..self.heroVo.level.."/"..G_LV()..heroCfg.heroLevel[self.heroVo.productOrder],size=18,pos={160,visibleSizeHeight-305},aPos={0.5,0.5},},
        {str=getlocal(heroListCfg[self.heroVo.hid].heroName),size=20,pos={160,visibleSizeHeight-283},aPos={0.5,0.5},color=color1},
        {str=G_LV()..levelStr,size=18,pos={385,visibleSizeHeight-305},aPos={0.5,0.5},},
        {str=getlocal(heroListCfg[self.heroVo.hid].heroName),size=20,pos={385,visibleSizeHeight-283},aPos={0.5,0.5},color=color2},
    }
    for k,v in pairs(lbTB) do
        local strLb=GetTTFLabel(v.str,v.size)
        if v.aPos then
            strLb:setAnchorPoint(ccp(v.aPos[1],v.aPos[2]))
        end
        if v.color then
            strLb:setColor(v.color)
        end
        strLb:setPosition(ccp(v.pos[1],v.pos[2]))
        self.bgLayer:addChild(strLb)
    end

    -- local rect = CCRect(0, 0, 50, 50);
    -- local capInSet = CCRect(20, 20, 10, 10);
    -- local function cellClick(hd,fn,idx)
    --     --return self:cellClick(idx)
    -- end
    -- local hei =250
    -- local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("hero_new_trial_down_bg.png",CCRect(5, 5, 605-5, 264-5),cellClick)
    -- backSprie:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-60, hei))
    -- backSprie:setPosition(ccp(self.bgLayer:getContentSize().width/2, 250))
    -- -- backSprie:ignoreAnchorPointForPosition(false);
    -- -- backSprie:setAnchorPoint(ccp(0,0));
    -- backSprie:setIsSallow(false)
    -- backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
    -- self.bgLayer:addChild(backSprie,1)

    local descLb = GetTTFLabel(getlocal("newhero_break_through_desc"),20)
    descLb:setAnchorPoint(ccp(0.5,0.5))
    descLb:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height-120))
    self.bgLayer:addChild(descLb)

    local midTitleBg=CCSprite:createWithSpriteFrameName("hero_new_info_title_bg.png")
    midTitleBg:setAnchorPoint(ccp(0.5,0.5))
    midTitleBg:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height-443))
    self.bgLayer:addChild(midTitleBg)

    local midTitleLb = GetTTFLabel(getlocal("newhero_break_through_mid_title"),20)
    midTitleLb:setAnchorPoint(ccp(0.5,0.5))
    midTitleLb:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height-443))
    self.bgLayer:addChild(midTitleLb)
    midTitleLb:setColor(ccc3(101,227,254))

    local tb,isSuccessUpdate,propsTb = heroVoApi:getThrouhNeedPropIconBySid(self.heroVo.hid,self.heroVo.productOrder,self.layerNum+1)
    for i=1,SizeOfTable(tb) do
        local icon = tb[i]
        icon:setAnchorPoint(ccp(0,0.5))
        icon:setPosition(55+118*(i-1),self.bgLayer:getContentSize().height-535)
        icon:setTouchPriority(-(self.layerNum-1)*20-1)
        self.bgLayer:addChild(icon)
        icon:setScale(70/icon:getContentSize().width)

        local requireLb=tolua.cast(icon:getChildByTag(i),"CCLabelTTF")
        requireLb:setPositionY(requireLb:getPositionY()-90)

        if(i==1)then
            itemStr = getlocal("newhero_break_through_soul_name")
            requireLb:setPositionY(requireLb:getPositionY()-40)

            local descLb = GetTTFLabel(itemStr,18)
            descLb:setAnchorPoint(ccp(0.5,0.5))
            descLb:setPosition(ccp(86+118*(i-1),self.bgLayer:getContentSize().height-597))
            self.bgLayer:addChild(descLb)
        end
    end

    local count = 1
    for k,v in pairs(propsTb) do
        local item = propCfg[k]

        local descLb = GetTTFLabel(getlocal(item.name),18)
        descLb:setAnchorPoint(ccp(0.5,0.5))
        descLb:setPosition(ccp(205+118*(count-1),self.bgLayer:getContentSize().height-597))
        self.bgLayer:addChild(descLb)

        count = count + 1
    end

    -- if isSuccessUpdate==false then
    --     local desLb=GetTTFLabelWrap(getlocal("notEnoughBreakthroughRes"),25,CCSizeMake(400,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    --     desLb:setAnchorPoint(ccp(0.5,0.5))
    --     desLb:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height-80))
    --     self.bgLayer:addChild(desLb)
    -- end

    local function callBack( ... )
        if isSuccessUpdate==false then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("notEnoughBreakthroughRes"),30)
            return
        end
        local function callback(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                for k,v in pairs(propsTb) do
                    bagVoApi:useItemNumId(tonumber(RemoveFirstChar(k)),v)
                end
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("heroBreakthroughSuccess"),30)

                if self.heroVo.productOrder+1>=4 then
                    local message={key="conThroughUp",param={G_getShowNameForGm(playerVoApi:getUid(),playerVoApi:getPlayerName()),heroVoApi:getHeroName(self.heroVo.hid),heroVoApi:getHeroStars(self.heroVo.productOrder+1)}}
                    chatVoApi:sendSystemMessage(message)
                end
                self.parent:refreshUI()
                self:close()
                local data={hid=self.heroVo.hid}
                eventDispatcher:dispatchEvent("hero.breakthrough",data)
            end
        end
        socketHelper:heroAdvance(self.heroVo.hid,callback)
    end
    local heroStr = getlocal("breakthrough")
    local okItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",callBack,nil,heroStr,25)
    local okBtn=CCMenu:createWithItem(okItem)
    okBtn:setTouchPriority(-(self.layerNum-1)*20-4)
    okBtn:setAnchorPoint(ccp(1,0.5))
    okBtn:setPosition(ccp(self.bgLayer:getContentSize().width/2,70))
    self.bgLayer:addChild(okBtn)
end

function heroBreakthroughNewDialog:dispose()
    self.expandIdx=nil
    self=nil
end




