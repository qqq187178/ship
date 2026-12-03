
heroSkillUpgradeNewDialog=smallDialog:new()

function heroSkillUpgradeNewDialog:new()
    local nc={
      bgLayer=nil,             --背景sprite
      dialogLayer,         --对话框层
      bgSize,
      isTouch,
      isUseAmi,
      refreshData={},     --需要刷新的数据
      message,
      isSizeAmi,
    }
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function heroSkillUpgradeNewDialog:init(vo,skillId,layerNum,parent,skillIdx)
    self.layerNum=layerNum
    self.isTouch=false
    self.isUseAmi=true
    self.heroVo=vo
    self.parent=parent
    local function touchHander()
    
    end
    local ifAwaken = false
    if vo.skill[skillId]==nil then
        local awakenSkill=equipCfg[vo.hid]["e1"].awaken.skill
        skillId=awakenSkill[skillId]
        ifAwaken=true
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
    local titleLb=GetTTFLabel(getlocal("heroSkillUpdate"),28)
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

    -- 技能图标
    local iconStr,addStr= heroVoApi:getSkillIconBySid(skillId)
    local icon = CCSprite:createWithSpriteFrameName(iconStr)
    icon:setAnchorPoint(ccp(0.5,0.5))
    icon:setPosition(ccp(195,self.bgLayer:getContentSize().height-165))
    self.bgLayer:addChild(icon)
    icon:setScale(90/icon:getContentSize().width)
    if addStr ~= nil then
        local addIcon = CCSprite:createWithSpriteFrameName(addStr)
        addIcon:setAnchorPoint(ccp(1,0))
        addIcon:setPosition(ccp(icon:getContentSize().width-2,2))
        icon:addChild(addIcon)
    end

    -- 技能数据
    local skillName =  getlocal(heroSkillCfg[skillId].name)
    local lv,value,isMax,skillLevel = heroVoApi:getHeroSkillLvAndValue(vo.hid,skillId,vo.productOrder,ifAwaken)
    local lvStr = getlocal("buffLv",{lv})
    local buffNameHighPos = self.bgLayer:getContentSize().height-110
    if G_getCurChoseLanguage() =="fr" then
        buffNameHighPos =buffNameHighPos+5
    end

    local color=G_ColorWhite
    if skillLevel then
        color=heroVoApi:getSkillColorByLv(skillLevel)
    end

    local lbTB={
            {str=skillName--[[getlocal("buffName",{skillName})]],size=20,pos={260,self.bgLayer:getContentSize().height-142},aPos={0,0.5},color=color},
            {str=lvStr,size=20,pos={260,self.bgLayer:getContentSize().height-180},aPos={0,0.5},},
            -- {str=getlocal("nextLvEffect"),size=23,pos={210,self.bgLayer:getContentSize().height-176},aPos={0,0.5},},
            -- {str=getlocal("effect"),size=23,pos={210,self.bgLayer:getContentSize().height-209},aPos={0,0.5},tag=100},
        }
    for k,v in pairs(lbTB) do
        local strLb=GetTTFLabelWrap(v.str,v.size,CCSizeMake(250,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        if v.aPos then
            strLb:setAnchorPoint(ccp(v.aPos[1],v.aPos[2]))
        end
        if v.color then
            strLb:setColor(v.color)
        end
        if v.tag then
            strLb:setTag(v.tag)
        end
        strLb:setPosition(ccp(v.pos[1],v.pos[2]-8))
        self.bgLayer:addChild(strLb)
    end
    local lbp=GetTTFLabel(getlocal("effect"),23)
    local value1=(vo.skill[skillId])*heroSkillCfg[skillId].attValuePerLv*100

    local lineSp=CCSprite:createWithSpriteFrameName("hero_new_line.png");
    lineSp:setAnchorPoint(ccp(0.5,0.5));
    lineSp:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height-234));
    self.bgLayer:addChild(lineSp,1)
    
    -- 效果数值
    local value1Str = value1.."%%"    
    if(skillIdx>self.heroVo.productOrder)then
        value1Str = value
    else
        if heroSkillCfg[skillId].attType=="antifirst" or heroSkillCfg[skillId].attType=="first" then
            value1=value1/100
            value1Str=value1
        end
    end

    local fsize=18
    if G_isLongLanguage() then
        fsize=16
    end

    local curLevelLb = GetTTFLabel(getlocal("newhero_skill_up_cur_level"),fsize)
    curLevelLb:setAnchorPoint(ccp(0,0.5))
    curLevelLb:setPosition(ccp(70,self.bgLayer:getContentSize().height-264))
    self.bgLayer:addChild(curLevelLb)
    curLevelLb:setColor(ccc3(101,227,254))

    local curDescLb = GetTTFLabelWrap(getlocal(heroSkillCfg[skillId].des,{value1Str}),fsize,CCSizeMake(400,60),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    curDescLb:setAnchorPoint(ccp(0,1))
    curDescLb:setPosition(ccp(70,self.bgLayer:getContentSize().height-285))
    self.bgLayer:addChild(curDescLb)

    local midTitleBg=CCSprite:createWithSpriteFrameName("hero_new_info_title_bg.png")
    midTitleBg:setAnchorPoint(ccp(0.5,1))
    midTitleBg:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height-420-50))
    self.bgLayer:addChild(midTitleBg)

    if(skillIdx<=self.heroVo.productOrder and isMax==false)then
        local value2=(vo.skill[skillId]+1)*heroSkillCfg[skillId].attValuePerLv*100
        local value2Str = value2.."%%"
        if heroSkillCfg[skillId].attType=="antifirst" or heroSkillCfg[skillId].attType=="first" then
            value2=value2/100
            value2Str=value2
        end

        local nextLevelLb = GetTTFLabel(getlocal("newhero_skill_up_next_level"),fsize)
        nextLevelLb:setAnchorPoint(ccp(0,0.5))
        nextLevelLb:setPosition(ccp(70,self.bgLayer:getContentSize().height-357-20))
        self.bgLayer:addChild(nextLevelLb)
        nextLevelLb:setColor(ccc3(101,227,254))

        local nextDescLb = GetTTFLabelWrap(getlocal(heroSkillCfg[skillId].des,{value2Str}),fsize,CCSizeMake(400,60),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        nextDescLb:setAnchorPoint(ccp(0,1))
        nextDescLb:setPosition(ccp(70,self.bgLayer:getContentSize().height-375-20))
        self.bgLayer:addChild(nextDescLb)

        local needTitleLb = GetTTFLabel(getlocal("newhero_skill_up_need"),20)
        needTitleLb:setAnchorPoint(ccp(0.5,0.5))
        needTitleLb:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height-445-50))
        self.bgLayer:addChild(needTitleLb)
        needTitleLb:setColor(ccc3(101,227,254))

        local fsize=18
        local yOffset = 0
        if G_isLongLanguage() then
            fsize=16
            yOffset = 10
        end

        --材料
        local tb,isSuccessUpdate,propsTb,nameTb= heroVoApi:getSkillNeedPropIconBySid(skillId,self.heroVo.skill[skillId],self.layerNum+1)
        for i=1,SizeOfTable(tb) do
            local icon = tb[i]
            icon:setAnchorPoint(ccp(0,0.5))
            icon:setPosition(55+118*(i-1),self.bgLayer:getContentSize().height-535-50+yOffset*2)
            icon:setTouchPriority(-(self.layerNum-1)*20-1)
            self.bgLayer:addChild(icon)
            icon:setScale(70/icon:getContentSize().width)

            local requireLb=tolua.cast(icon:getChildByTag(i),"CCLabelTTF")
            requireLb:setPositionY(requireLb:getPositionY()-80-yOffset*3)
        end

        local count = 1
        for k,v in pairs(nameTb) do
            -- local item = propCfg[k]

            local descLb = GetTTFLabelWrap(v,fsize,CCSizeMake(110,60),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            descLb:setAnchorPoint(ccp(0.5,0.5))
            descLb:setPosition(ccp(55+70/2+118*(count-1),self.bgLayer:getContentSize().height-597-50+yOffset*1.5))
            self.bgLayer:addChild(descLb)

            count = count + 1
        end

        -- 升级按钮
        local function callBack()
            if isSuccessUpdate==false then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("noEnoughSkill"),30)
                do
                    return
                end
            end

            local function callback(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then

                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("newGetSkillUpdateSuccess"),30)
                    for k,v in pairs(propsTb) do
                        bagVoApi:useItemNumId(tonumber(RemoveFirstChar(k)),v)
                    end

                    self:close()
                end
            end
            socketHelper:heroUpgradeskill(self.heroVo.hid,skillId,callback)
        end
        local okItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",callBack,nil,getlocal("upgradeBuild"),25)
        local okBtn=CCMenu:createWithItem(okItem)
        okBtn:setTouchPriority(-(layerNum-1)*20-2)
        --okBtn:setAnchorPoint(ccp(1,0.5))
        okBtn:setPosition(ccp(dialogBg:getContentSize().width/2,70))
        dialogBg:addChild(okBtn)
    elseif(skillIdx>self.heroVo.productOrder)then -- 是否解锁
        local needTitleLb = GetTTFLabel(getlocal("newhero_skill_unlock_need_title"),20)
        needTitleLb:setAnchorPoint(ccp(0.5,0.5))
        needTitleLb:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height-445-50))
        self.bgLayer:addChild(needTitleLb)
        needTitleLb:setColor(ccc3(101,227,254))

        local descLb = GetTTFLabelWrap(getlocal("newhero_skill_unlock_need_desc",{skillIdx}),20,CCSizeMake(380,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
        descLb:setAnchorPoint(ccp(0.5,0.5))
        descLb:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height-550-50))
        self.bgLayer:addChild(descLb)
        descLb:setColor(ccc3(249,78,65))

        -- 按钮
        local function callBack()
            self:close()
        end
        local okItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",callBack,nil,getlocal("fight_close"),25)
        local okBtn=CCMenu:createWithItem(okItem)
        okBtn:setTouchPriority(-(layerNum-1)*20-2)
        --okBtn:setAnchorPoint(ccp(1,0.5))
        okBtn:setPosition(ccp(dialogBg:getContentSize().width/2,70))
        dialogBg:addChild(okBtn)
    else -- 满级
        local needTitleLb = GetTTFLabel(getlocal("newhero_skill_max_title"),20)
        needTitleLb:setAnchorPoint(ccp(0.5,0.5))
        needTitleLb:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height-445-50))
        self.bgLayer:addChild(needTitleLb)
        needTitleLb:setColor(ccc3(101,227,254))

        local descLb = GetTTFLabel(getlocal("newhero_skill_max_desc"),20)
        descLb:setAnchorPoint(ccp(0.5,0.5))
        descLb:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height-550-50))
        self.bgLayer:addChild(descLb)
        -- descLb:setColor(ccc3(249,78,65))

        -- 按钮
        local function callBack()
            self:close()
        end
        local okItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",callBack,nil,getlocal("fight_close"),25)
        local okBtn=CCMenu:createWithItem(okItem)
        okBtn:setTouchPriority(-(layerNum-1)*20-2)
        --okBtn:setAnchorPoint(ccp(1,0.5))
        okBtn:setPosition(ccp(dialogBg:getContentSize().width/2,70))
        dialogBg:addChild(okBtn)
    end
end

function heroSkillUpgradeNewDialog:dispose()
    self.parent:refreshUI()
    self.expandIdx=nil
end


