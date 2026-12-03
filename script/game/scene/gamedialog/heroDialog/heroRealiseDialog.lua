
heroRealiseDialog=commonDialog:new()

function heroRealiseDialog:new(heroVo,layerNum,parent)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    nc.layerNum=layerNum
    nc.heroVo=heroVo
    nc.parent=parent
    nc.useMedalBtn=nil
    nc.ownedSkillList=nil
    nc.newSkillList=nil
    nc.curChooseCard=nil

    nc.showTvNum = 0
    nc.layerTb = {}
    G_ap("public/hero/heroHonor")
    return nc
end

function heroRealiseDialog:updateSkillList()
    self.heroVo=G_clone(heroVoApi:getHeroByHid(self.heroVo.hid))
    local rList=heroVoApi:getRealiseSkillList(self.heroVo.hid)
    self.ownedSkillList=G_clone(self.heroVo.honorSkill)
    self.newSkillList={}
    for k,v in pairs(rList) do
        for m,n in pairs(v) do
            table.insert(self.newSkillList,{m,n})
        end
    end
    self.showTvNum = SizeOfTable(self.newSkillList)
end

function heroRealiseDialog:initLayer()

    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end

    G_addSp_noPlist(self.bgLayer, "public/hero/heroMainBkg.jpg", ccp(0, G_SH-75), {anchorCcp=ccp(0, 1), childNum=0})

    G_addScale9Sp(self.bgLayer, ccp(0, 0), "hero_info_bkg2.png", CCRect(320, 80, 1, 1), CCSizeMake(G_SW, G_VisibleSizeHeight-270-2), {anchorCcp=ccp(0, 0)})

    local heroIcon=heroVoApi:getHeroIcon2(self.heroVo.hid, self.heroVo.productOrder, self.bgLayer)
    heroIcon:setAnchorPoint(ccp(0.5,0.5))
    heroIcon:setPosition(100, G_SH-170)
    heroIcon:setScale(0.8)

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
        local tabColor={G_ColorWhite,G_ColorYellowPro,G_ColorWhite,G_ColorYellowPro,G_ColorWhite,G_ColorYellowPro,G_ColorWhite}
        if(heroVoApi:heroHonor2IsOpen())then
            for i=1,3 do
                table.insert(tabStr,1,getlocal("hero_honor_info_tip_"..tostring(3 + i)))
                table.insert(tabStr,1,"\n")
                table.insert(tabColor,1,G_ColorYellowPro)
                table.insert(tabColor,1,G_ColorWhite)
            end
        end
        smallDialog:showTableViewSureWithColorTb("PanelHeaderPopup.png",CCSizeMake(600,750),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("help"),tabStr,tabColor,true,self.layerNum+1)
    end 
    -- 添加英雄信息按钮
    local heroInfoItem = GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",itemTouch,11,nil,nil)
    local menu = CCMenu:createWithItem(heroInfoItem)
    menu:setPosition(ccp(G_VisibleSizeWidth-40,G_VisibleSizeHeight-100))
    menu:setTouchPriority(-(self.layerNum-1)*20-4)
    self.bgLayer:addChild(menu)
    
    local lbx=200
    local qualityLevel,qualityStr,qualityLevelColor=heroVoApi:getQualityLevel(self.heroVo.realiseNum)
    local skillMaxLevel,isLevelMax=heroVoApi:getSkillMaxLevel(self.heroVo.hid)
    local color=heroVoApi:getHeroColor(self.heroVo.productOrder)
    local skillLevelStr=getlocal("hero_honor_skill_level",{skillMaxLevel})
    local skillLevelColor=G_textColor
    if(qualityLevel>=#heroFeatCfg.aptitude - 1)then
        qualityStr=qualityStr..getlocal("hero_honor_level_max")
    end
    if isLevelMax==true then
        skillLevelStr=skillLevelStr..getlocal("hero_honor_level_max")
        skillLevelColor=G_weakWarningColor
    end
    local lbTB={
        {str=getlocal("hero_honor_quality_level",{qualityStr}),size=G_t5,pos={lbx,G_SH-130},aPos={0,0.5},color=qualityLevelColor,tag=102,lbWidth=300},
        {str=skillLevelStr,size=G_t5,pos={lbx,G_SH-180},aPos={0,0.5},color=skillLevelColor,tag=103,lbWidth=380},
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
        if k~=2 and v.color then
            strLb:setColor(v.color)
        end
        strLb:setPosition(ccp(v.pos[1],v.pos[2]))
        self.bgLayer:addChild(strLb)
        if v.tag~=nil then
            strLb:setTag(v.tag)
        end
    end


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
    local function callBack()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if(self.curChooseCard>self.heroVo.productOrder - heroFeatCfg.fusionLimit)then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("hero_honor_unlock2"),30)
            do return end
        end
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
                    self.gemNumLb:setString(getlocal("ownedGem",{FormatNumber(playerVoApi:getGems())}))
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
                    heroVoApi:realiseSkillUpdate(hid,self.curChooseCard,skillList)
                    self:refresh()
                    eventDispatcher:dispatchEvent("hero.honor",{type="update"})
                end

                -- 补给品使用打点
                local events={}
                events["hero_honor_realise"] = {type=1}
                statisticsHelper:behaviorEvents(events)
            end
        end
        local type=1
        if index==1 then
            type=2
        end
        local isSame
        if((self.curChooseCard==1 and self.heroVo.realiseID==nil) or self.curChooseCard==self.heroVo.realiseID)then
            isSame=true
        else
            isSame=false
        end
        local function onConfirm()
            if(self.curChooseCard==1)then
                socketHelper:heroApperception(hid,type,nil,heroApperceptionCallback)
            else
                socketHelper:heroApperception(hid,type,self.curChooseCard,heroApperceptionCallback)
            end
        end
        if(isSame==false and #self.newSkillList>0)then
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),getlocal("hero_honor_realiseConfirm"),nil,self.layerNum+1)
        else
            onConfirm()
        end
    end
    local heroStr = getlocal("hero_honor_realise")
    local realiseItem=GetButtonItem("newUI_btn4.png","newUI_btn4.png","newUI_btn4.png",callBack,nil,heroStr,25,101)
    realiseItem:setScale(0.9)
    realiseItem:setPosition(G_SW*0.5,40)
    local realiseBtn=CCMenu:createWithItem(realiseItem)
    -- local lbMenu=tolua.cast(realiseItem:getChildByTag(101),"CCLabelTTF")
    -- lbMenu:setScaleX(1/0.9)
    -- lbMenu:setAnchorPoint(ccp(1,0.5))
    -- lbMenu:setPositionX(260)
    realiseBtn:setTouchPriority(-(self.layerNum-1)*20-4)
    realiseBtn:setPosition(0,0)
    realiseBtn:setTag(202)
    self.bgLayer:addChild(realiseBtn,100)

    local btnX=realiseItem:getPositionX() - realiseItem:getContentSize().width*0.9/2
    local gemSp1=CCSprite:createWithSpriteFrameName("IconGold.png")
    gemSp1:setAnchorPoint(ccp(0,0.5))
    gemSp1:setScale(1.2)
    gemSp1:setPosition(btnX + 25,realiseItem:getPositionY()+realiseItem:getContentSize().height/2+gemSp1:getContentSize().height/2)
    self.bgLayer:addChild(gemSp1,2)
    local gemNum=gemCost
    self.gemLb=GetTTFLabel(gemNum,23)
    self.gemLb:setAnchorPoint(ccp(0,0.5))
    self.gemLb:setPosition(ccp(gemSp1:getPositionX() + gemSp1:getContentSize().width + 10,gemSp1:getPositionY()))
    self.bgLayer:addChild(self.gemLb,2)
    if(gemCost>playerVoApi:getGems())then
        self.gemLb:setColor(G_ColorRed)
    end

    local propSp1=CCSprite:createWithSpriteFrameName("icon_866.png")
    propSp1:setAnchorPoint(ccp(0,0.5))
    propSp1:setPosition(btnX + 25,gemSp1:getPositionY())
    self.bgLayer:addChild(propSp1,2)
    propSp1:setVisible(false)
    propSp1:setScale(0.8)
    self.propLb=GetTTFLabel(FormatNumber(propNum),23)
    self.propLb:setAnchorPoint(ccp(0,0.5))
    self.propLb:setPosition(ccp(propSp1:getPositionX() + gemSp1:getContentSize().width + 10,propSp1:getPositionY()))
    self.bgLayer:addChild(self.propLb,2)
    self.propLb:setVisible(false)
    
    local gemSp2=CCSprite:createWithSpriteFrameName("IconGold.png")
    gemSp2:setScale(1.2)
    gemSp2:setAnchorPoint(ccp(0,0.5))
    gemSp2:setPosition(G_SW*0.5+20,120)
    self.bgLayer:addChild(gemSp2,2)
    self.gemNumLb=GetTTFLabel(getlocal("ownedGem",{FormatNumber(playerVoApi:getGems())}),G_getLS(22,18))
    self.gemNumLb:setAnchorPoint(ccp(0,0.5))
    self.gemNumLb:setPosition(G_getPx(gemSp2) + gemSp2:getContentSize().width + 10,120)
    self.bgLayer:addChild(self.gemNumLb,2)

    local propSp2=CCSprite:createWithSpriteFrameName("icon_866.png")
    propSp2:setAnchorPoint(ccp(0,0.5))
    propSp2:setScale(0.8)
    propSp2:setPosition(ccp(G_SW*0.5,120))
    propSp2:setVisible(false)
    self.bgLayer:addChild(propSp2,2)
    self.propNumLb=GetTTFLabel(getlocal("ownedGem",{FormatNumber(hasPropNum)}),G_getLS(22,18))
    self.propNumLb:setAnchorPoint(ccp(0,0.5))
    self.propNumLb:setPosition(G_SW*0.5 + gemSp1:getContentSize().width + 10,120)
    self.bgLayer:addChild(self.propNumLb,2)
    self.propNumLb:setVisible(false)

    local function changeHandler()
        local index=self.useMedalBtn:getSelectedIndex()
        if index==0 then
            if self.gemLb then
                self.gemLb:setVisible(true)
            end
            if gemSp1 then
                gemSp1:setVisible(true)
            end
            if self.gemNumLb then
                self.gemNumLb:setVisible(true)
            end
            if gemSp2 then
                gemSp2:setVisible(true)
            end
            if self.propLb then
                self.propLb:setVisible(false)
            end
            if propSp1 then
                propSp1:setVisible(false)
            end
            if self.propNumLb then
                self.propNumLb:setVisible(false)
            end
            if propSp2 then
                propSp2:setVisible(false)
            end
        else
            if self.gemLb then
                self.gemLb:setVisible(false)
            end
            if gemSp1 then
                gemSp1:setVisible(false)
            end
            if self.gemNumLb then
                self.gemNumLb:setVisible(false)
            end
            if gemSp2 then
                gemSp2:setVisible(false)
            end
            if self.propLb then
                self.propLb:setVisible(true)
            end
            if propSp1 then
                propSp1:setVisible(true)
            end
            if self.propNumLb then
                self.propNumLb:setVisible(true)
            end
            if propSp2 then
                propSp2:setVisible(true)
            end
        end
    end
    local tabBtn=CCMenu:create()
    local selectSp1 = CCSprite:createWithSpriteFrameName("newUI_select2.png")
    local selectSp2 = CCSprite:createWithSpriteFrameName("newUI_select2.png")
    local menuItemSp1 = CCMenuItemSprite:create(selectSp1,selectSp2)
    local selectSp3 = CCSprite:createWithSpriteFrameName("newUI_select1.png")
    local selectSp4 = CCSprite:createWithSpriteFrameName("newUI_select1.png")
    local menuItemSp2 = CCMenuItemSprite:create(selectSp3,selectSp4)
    menuItemSp1:setScale(0.9)
    menuItemSp2:setScale(0.9)
    self.useMedalBtn = CCMenuItemToggle:create(menuItemSp1)
    self.useMedalBtn:addSubItem(menuItemSp2)
    self.useMedalBtn:setAnchorPoint(CCPointMake(0,0.5))
    self.useMedalBtn:setPosition(0,0)
    self.useMedalBtn:registerScriptTapHandler(changeHandler)
    -- self.useMedalBtn:setSelectedIndex(0)
    tabBtn:addChild(self.useMedalBtn)
    tabBtn:setPosition(ccp(30,120))
    tabBtn:setTouchPriority(-(self.layerNum-1)*20-5)
    self.bgLayer:addChild(tabBtn,2)


    local useLb=GetTTFLabel(getlocal("hero_honor_use_medal"),G_getLS(22,18))
    useLb:setAnchorPoint(ccp(0,0.5))
    useLb:setPosition(ccp(90,120))
    self.bgLayer:addChild(useLb,2)
end

--设置对话框里的tableView
function heroRealiseDialog:initTableView()

    self:updateSkillList()
    self.curChooseCard=1
    if(self.heroVo.realiseID)then
        self.curChooseCard=self.heroVo.realiseID
    end

    self:initLayer()

    self:initTabLayer()

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW,G_VisibleSizeHeight - 640),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(ccp(0,150))
    self.bgLayer:addChild(self.tv,2)
    self.tv:setMaxDisToBottomOrTop(50)
end

function heroRealiseDialog:refreshTabLayer(k)
    local bgWidth = G_VisibleSizeWidth - 30
    local bgHeight = G_VisibleSizeHeight - 420
    local posY = bgHeight-125
    local cellHeight = 128
    local skillNum -- 授勋技能数
    if heroVoApi:heroHonor2IsOpen()==true then
        skillNum=2
    else
        skillNum=1
        posY = bgHeight-100
        cellHeight = 165
    end
    if k<=skillNum then
        local background = self.layerTb[k]
        if background==nil then
            do return end
        end
        local tmpSp = background:getChildByTag(1056)
        if tmpSp then
            tmpSp:removeFromParentAndCleanup(true)
            tmpSp = nil
        end
        local realIndex = k
        if(self.ownedSkillList[realIndex] and self.ownedSkillList[realIndex][1])then
            
            local backSprie=G_addScale9Sp(background, ccp(0,posY), "hero_info_bkg1.png", CCRect(10, 15, 1, 1), CCSizeMake(G_SW, cellHeight), {tag=1056, anchorCcp=ccp(0,0.5), childNum=1})

            local sid=self.ownedSkillList[realIndex][1]
            local skillLevel=self.ownedSkillList[realIndex][2]
            local lvStr,value,isMax,skillLv = heroVoApi:getHeroHonorSkillLvAndValue(self.heroVo.hid,sid,self.heroVo.productOrder)
            local nameStr=getlocal(heroSkillCfg[sid].name)

            local iconPic = heroVoApi:getSkillIconBySid(sid)
            local icon=CCSprite:createWithSpriteFrameName(iconPic)
            icon:setAnchorPoint(ccp(0,0.5))
            icon:setPosition(10,backSprie:getContentSize().height/2)
            backSprie:addChild(icon)

            local color=G_ColorWhite
            if skillLevel then
                color=heroVoApi:getSkillColorByLv(skillLevel)
            end

            local nameLb=GetTTFLabelWrap(getlocal(heroSkillCfg[sid].name)..lvStr,22,CCSizeMake(backSprie:getContentSize().width-30-icon:getContentSize().width,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
            nameLb:setColor(color)
            nameLb:setAnchorPoint(ccp(0,1))
            nameLb:setPosition(icon:getPositionX()+icon:getContentSize().width+10,icon:getPositionY()+icon:getContentSize().height/2)
            backSprie:addChild(nameLb)

            local descLb=GetTTFLabelWrap(getlocal(heroSkillCfg[sid].des,{value}),G_t11,CCSizeMake(backSprie:getContentSize().width-30-icon:getContentSize().width,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
            descLb:setAnchorPoint(ccp(0,0))
            descLb:setPosition(nameLb:getPositionX(),icon:getPositionY()-icon:getContentSize().height/2)
            backSprie:addChild(descLb)
        else

            local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("newUI_task_item_bg.png",CCRect(25, 25, 5, 5),function()end)
            backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth-50, cellHeight))
            backSprie:ignoreAnchorPointForPosition(false)
            backSprie:setAnchorPoint(ccp(0.5,0.5))
            backSprie:setIsSallow(false)
            backSprie:setTouchPriority(-(self.layerNum-1)*20-4)
            backSprie:setPosition(bgWidth/2,posY)
            backSprie:setTag(1056)
            background:addChild(backSprie,1)
            
            local icon=CCSprite:createWithSpriteFrameName("heroHeadBG.png")
            icon:setScale(100/icon:getContentSize().width)
            icon:setAnchorPoint(ccp(0,0.5))
            icon:setPosition(ccp(20,backSprie:getContentSize().height/2))
            backSprie:addChild(icon,1)
            if(self.heroVo.productOrder<heroFeatCfg.fusionLimit + realIndex)then
                local lockIcon=CCSprite:createWithSpriteFrameName("tender_lock_icon.png")
                lockIcon:setPosition(icon:getPositionX()+50,icon:getPositionY())
                backSprie:addChild(lockIcon,2)
                local lockLb=GetTTFLabelWrap(getlocal("hero_honor_unlock2"),23,CCSizeMake(backSprie:getContentSize().width-130,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                lockLb:setAnchorPoint(ccp(0,0.5))
                lockLb:setPosition(lockIcon:getPositionX()+lockIcon:getContentSize().width+10,icon:getPositionY())
                backSprie:addChild(lockLb)
            end
        end

        -- local titleSp=CCSprite:createWithSpriteFrameName("ladder_detail_title.png")
        -- titleSp:setAnchorPoint(ccp(0,1))
        -- titleSp:setPosition(3,bgHeight-205)
        -- background:addChild(titleSp,1)

        local titleLb=GetTTFLabel(getlocal("hero_honor_can_use_skill"),22)
        titleLb:setAnchorPoint(ccp(0.5,0.5))
        titleLb:setPosition(G_SW*0.5,bgHeight-205)
        background:addChild(titleLb,1)
    end
end

function heroRealiseDialog:initTabLayer()
    local bgWidth = G_SW
    local bgHeight = G_VisibleSizeHeight - 420
    local posY = bgHeight-125
    local cellHeight = 128
    local skillNum -- 授勋技能数
    if heroVoApi:heroHonor2IsOpen()==true then
        skillNum=2
    else
        skillNum=1
        posY = bgHeight-100
        cellHeight = 165
    end

    for k=1,skillNum do
        local background=G_addScale9Sp(self.bgLayer, ccp(0,0), "hero_info_bkg1.png", CCRect(10, 15, 1, 1), CCSizeMake(bgWidth,bgHeight), {anchorCcp=ccp(0,1), childNum=1, opacity=0})
        if k==self.curChooseCard then
            background:setPosition(0,G_VisibleSizeHeight-270)
            background:setVisible(true)
        else
            background:setPosition(-9999,G_VisibleSizeHeight-270)
            background:setVisible(false)
        end
        table.insert(self.layerTb,background)

        self:refreshTabLayer(k)
    end

    if heroVoApi:heroHonor2IsOpen()==true then
        local tabTb = {}
        local function tabClick(tag)
            PlayEffect(audioCfg.mouseClick)
            if(skillNum==1 or tag==self.curChooseCard)then
                do return end
            end
            if(tag>1 and self.heroVo.productOrder<=heroFeatCfg.fusionLimit2[1])then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("hero_honor_unlock2"),30)
                do return end
            end
            self.curChooseCard=tag
            for k,v in pairs(tabTb) do
                local tabBtnLabel=tolua.cast(v:getChildByTag(11),"CCLabelTTF")
                if v:getTag()==tag then
                    v:setEnabled(false)
                    if self.layerTb[k] then
                        self.layerTb[k]:setPositionX(0)
                        self.layerTb[k]:setVisible(true)
                    end
                    if tabBtnLabel then
                        tabBtnLabel:setColor(ccc3(183,247,255))
                    end
                else
                    v:setEnabled(true)
                    if self.layerTb[k] then
                        self.layerTb[k]:setPositionX(-9999)
                        self.layerTb[k]:setVisible(false)
                    end
                    if tabBtnLabel then
                        tabBtnLabel:setColor(ccc3(112,148,163))
                    end
                end
            end
            self:clickSmallTab()
        end

        local tabItem1 = GetButtonItem4("hero_equip_tabBtn2.png","hero_equip_tabBtn1.png",nil,tabClick)
        tabItem1:setAnchorPoint(ccp(1,1))
        tabItem1:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-270-2)
        local itemScale = (bgWidth/2)/tabItem1:getContentSize().width
        tabItem1:setScaleX(itemScale)
        
        local titleLb1=GetTTFLabelWrap(getlocal("hero_honor_skill_tab_1"),G_t5,CCSizeMake(tabItem1:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        titleLb1:setTag(11)
        titleLb1:setPosition(ccp(tabItem1:getContentSize().width/2,tabItem1:getContentSize().height/2))
        titleLb1:setScaleX(1/itemScale)
        tabItem1:addChild(titleLb1,6)

        local tabItem2 = GetButtonItem4("hero_equip_tabBtn2.png","hero_equip_tabBtn1.png",nil,tabClick)
        tabItem2:setAnchorPoint(ccp(0,1))
        tabItem2:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-270-2)
        tabItem2:setScaleX(itemScale)

        local titleLb2=GetTTFLabelWrap(getlocal("hero_honor_skill_tab_2"),G_t5,CCSizeMake(tabItem2:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        titleLb2:setTag(11)
        titleLb2:setPosition(ccp(tabItem2:getContentSize().width/2,tabItem2:getContentSize().height/2))
        titleLb2:setScaleX(1/itemScale)
        tabItem2:addChild(titleLb2,6)

        if self.curChooseCard==1 then
            tabItem1:setEnabled(false)
            titleLb1:setColor(ccc3(183,247,255))
        else
            tabItem2:setEnabled(false)
            titleLb2:setColor(ccc3(183,247,255))
        end

        local tabMenu = CCMenu:create()
        tabMenu:addChild(tabItem1)
        tabMenu:addChild(tabItem2)
        tabMenu:setTouchPriority(-(self.layerNum-1)*20-5)
        tabMenu:setPosition(0,0)
        self.bgLayer:addChild(tabMenu,2)

        tabItem1:setTag(1)
        tabItem2:setTag(2)
        table.insert(tabTb,tabItem1)
        table.insert(tabTb,tabItem2)

        self:clickSmallTab()
    end
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function heroRealiseDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.showTvNum
    elseif fn=="tableCellSizeForIndex" then
        if G_VisibleSizeHeight==960 then
            return CCSizeMake(G_SW,G_getLS(134,134+20))
        else
            return CCSizeMake(G_SW,G_getLS(145,145+20))
        end
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local bgWidth = G_SW
        local bgHeight = 139
        if G_VisibleSizeHeight==960 then
            bgHeight = 128
        end

        -- local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("newUI_task_item_bg.png",CCRect(25, 25, 5, 5),function()end)
        -- backSprie:setContentSize(CCSizeMake(bgWidth, bgHeight))
        -- backSprie:ignoreAnchorPointForPosition(false)
        -- backSprie:setAnchorPoint(ccp(0.5,0.5))
        -- backSprie:setIsSallow(false)
        -- backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
        -- backSprie:setPosition((G_VisibleSizeWidth - 30)/2,(bgHeight+6)/2)
        -- cell:addChild(backSprie)

        local backSprie=G_addScale9Sp(cell, ccp(0,0), "hero_info_bkg1.png", CCRect(10, 15, 1, 1), CCSizeMake(G_SW,bgHeight), {anchorCcp=ccp(0,0), childNum=1})

        local flag
        if((self.heroVo.realiseID==nil and self.curChooseCard==1) or (self.heroVo.realiseID==self.curChooseCard))then
            flag=true
        else
            flag=false
        end
        local index = idx+1
        if(flag==true and self.newSkillList and self.newSkillList[index] and self.newSkillList[index][1])then
            local hid=self.heroVo.hid
            local sid=self.newSkillList[index][1]
            local skillLevel=self.newSkillList[index][2]
            local nameStr,icon,descStr,descWidth 
            if(sid==heroFeatCfg.tianming.id)then
                nameStr=getlocal(heroFeatCfg.tianming.name)
                icon=CCSprite:createWithSpriteFrameName(heroFeatCfg.tianming.icon)
                descStr = getlocal("skill_des_s2000")
                descWidth = backSprie:getContentSize().width-200-icon:getContentSize().width
            else
                nameStr=getlocal(heroSkillCfg[sid].name).. " "..getlocal("fightLevel",{skillLevel})
                local iconPic = heroVoApi:getSkillIconBySid(sid)
                icon=CCSprite:createWithSpriteFrameName(iconPic)

                local value=skillLevel*heroSkillCfg[sid].attValuePerLv*100
                local valueStr=heroVoApi:formatAttValueByType(heroSkillCfg[sid].attType,value,true)
                descStr = getlocal(heroSkillCfg[sid].des,{valueStr})
                descWidth = backSprie:getContentSize().width-120-icon:getContentSize().width
            end
            icon:setAnchorPoint(ccp(0,0.5))
            icon:setPosition(ccp(10,bgHeight/2))
            backSprie:addChild(icon)
            local color=G_ColorWhite
            if skillLevel then
                color=heroVoApi:getSkillColorByLv(skillLevel)
            end
            local addH=G_getLS(0,10)
            local nameLb=GetTTFLabelWrap(nameStr,G_getLS(23,18),CCSizeMake(descWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
            nameLb:setColor(color)
            nameLb:setAnchorPoint(ccp(0,0))
            nameLb:setPosition(icon:getPositionX()+icon:getContentSize().width+10,icon:getPositionY()+10+addH)
            backSprie:addChild(nameLb)

            local descLb=GetTTFLabelWrap(descStr,G_getLS(G_t11,18),CCSizeMake(descWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
            descLb:setAnchorPoint(ccp(0,1))
            descLb:setPosition(nameLb:getPositionX(),icon:getPositionY()+5+addH)
            backSprie:addChild(descLb)

            local function onReplace()
                if self.tv and self.tv:getIsScrolled()==true then
                    do return end
                end
                if G_checkClickEnable()==false then
                    do return end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                local function onConfirm()
                    local function heroUseskillCallback(fn,data)
                        local ret,sData=base:checkServerData(data)
                        if ret==true then
                            if(sid==heroFeatCfg.tianming.id)then
                                local skillTb=self.heroVo.skill
                                local heroVo=heroVoApi:getHeroByHid(self.heroVo.hid)
                                local skillTbNew=heroVo.skill
                                local upSid,oldLv,newLv
                                for sid,sLv in pairs(skillTbNew) do
                                    if(skillTb[sid] and sLv>skillTb[sid])then
                                        upSid=sid
                                        oldLv=skillTb[sid]
                                        newLv=sLv
                                    end
                                end
                                self:showTianmingDialog(upSid,oldLv,newLv)
                            else
                                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("hero_honor_change_success"),30)
                            end
                            self:refresh()
                            if sid~=heroFeatCfg.tianming.id then
                                self:refreshTabLayer(self.curChooseCard)
                            end
                            if self.parent and self.parent.refreshTv then
                                self.parent:refreshTv()
                            end

                            -- 替换授勋技能打点
                            local events={}
                            events["hero_honor_skill_replace_"..sid] = {type=1}
                            statisticsHelper:behaviorEvents(events)
                        end
                    end
                    local sidIndex=heroVoApi:getHonorSidIndex(hid,sid)
                    if sidIndex and sidIndex>0 then
                        if(self.curChooseCard==1)then
                            socketHelper:heroUseskill(hid,sidIndex,nil,heroUseskillCallback)
                        else
                            socketHelper:heroUseskill(hid,sidIndex,self.curChooseCard,heroUseskillCallback)
                        end
                    end
                end
                local replaceID=self.heroVo.realiseID or 1
                if(self.ownedSkillList[replaceID] and self.ownedSkillList[replaceID][1])then
                    local oldSid=self.ownedSkillList[replaceID][1]
                    local oldSkillLevel=self.ownedSkillList[replaceID][2]
                    local oldNameStr=getlocal(heroSkillCfg[oldSid].name)
                    if(sid==heroFeatCfg.tianming.id)then
                        onConfirm()
                    else
                        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),getlocal("hero_honor_change_skill_desc",{getlocal(heroSkillCfg[sid].name),skillLevel,oldNameStr,oldSkillLevel}),nil,self.layerNum+1)
                    end
                else
                    onConfirm()
                end
            end
            local menuItem
            if(sid==heroFeatCfg.tianming.id)then
                menuItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",onReplace,10,getlocal("use"),25)
                menuItem:setScale(0.85)
                menuItem:setPosition(bgWidth-85,bgHeight/2)
            else
                menuItem=GetButtonItem("newUI_select2.png","newUI_select2.png","newUI_select2.png",onReplace,10)
                menuItem:setPosition(bgWidth-50,bgHeight/2)
            end
            local menu = CCMenu:createWithItem(menuItem)
            menu:setPosition(ccp(0,0))
            menu:setTouchPriority(-(self.layerNum-1)*20-3)
            backSprie:addChild(menu)
        else
            if(index==3 and self.heroVo.productOrder<=heroFeatCfg.fusionLimit2[1])then
                local lockIcon=CCSprite:createWithSpriteFrameName("tender_lock_icon.png")
                lockIcon:setAnchorPoint(ccp(0.5,0))
                lockIcon:setPosition(ccp(bgWidth/2,bgHeight/2-9))
                backSprie:addChild(lockIcon)
                local lockLb=GetTTFLabelWrap(getlocal("hero_honor_unlock2"),23,CCSizeMake(bgWidth - 20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                lockLb:setPosition(bgWidth/2,35)
                backSprie:addChild(lockLb)
            end
        end
        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then
    elseif fn=="ccTouchEnded"  then
    end
end

function heroRealiseDialog:clickSmallTab()
    local newSkillList={}
    if (self.curChooseCard==self.heroVo.realiseID) or (self.curChooseCard==1 and self.heroVo.realiseID==nil) then
        newSkillList=self.newSkillList
    end
    self.showTvNum = SizeOfTable(newSkillList)
    if self.showTvNum==0 or self.curChooseCard>self.heroVo.productOrder - heroFeatCfg.fusionLimit then
        local unlockStr
        if(self.curChooseCard>self.heroVo.productOrder - heroFeatCfg.fusionLimit)then
            unlockStr=getlocal("hero_honor_unlock2")
        else
            unlockStr=getlocal("hero_honor_realiseGet")
        end
        if self.unlockLb==nil then
            self.unlockLb=GetTTFLabelWrap(unlockStr,25,CCSizeMake(G_VisibleSizeWidth - 60,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            self.unlockLb:setColor(G_ColorYellowPro)
            self.unlockLb:setPosition((G_VisibleSizeWidth - 50)/2,150+(G_VisibleSizeHeight - 680)/2)
            self.bgLayer:addChild(self.unlockLb,2)
        else
            self.unlockLb:setVisible(true)
            self.unlockLb:setString(unlockStr)
        end
    else
        if self.unlockLb then
            self.unlockLb:setVisible(false)
        end
    end
    if self.tv then
        self.tv:reloadData()
    end
end

function heroRealiseDialog:refresh()
    self:updateSkillList()

    local qualityLevel,qualityStr,color=heroVoApi:getQualityLevel(self.heroVo.realiseNum)
    if(qualityLevel>=#heroFeatCfg.aptitude - 1)then
        qualityStr=qualityStr..getlocal("hero_honor_level_max")
    end
    local skillMaxLevel,isLevelMax=heroVoApi:getSkillMaxLevel(self.heroVo.hid)

    local qualityLvLb=tolua.cast(self.bgLayer:getChildByTag(102),"CCLabelTTF")
    if qualityLvLb then
        qualityLvLb:setString(getlocal("hero_honor_quality_level",{qualityStr}))
    end
    local maxSkillLvLb=self.bgLayer:getChildByTag(103)
    if maxSkillLvLb then
        maxSkillLvLb=tolua.cast(maxSkillLvLb,"CCLabelTTF")
        local skillLevelStr=getlocal("hero_honor_skill_level",{skillMaxLevel})
        if isLevelMax==true then
            skillLevelStr=skillLevelStr..getlocal("hero_honor_level_max")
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
    if self.propLb then
        self.propLb:setString(FormatNumber(propNum))
    end
    if self.propNumLb then
        local pStr=getlocal("ownedGem",{FormatNumber(hasPropNum)})
        self.propNumLb:setString(pStr)
    end

    if self.gemLb then
        local gemCost=heroVoApi:getGemCost(self.heroVo.hid)
        self.gemLb:setString(gemCost)
    end

    self:clickSmallTab()
end

function heroRealiseDialog:showTianmingDialog(sid,oldLv,newLv)
    if(self.tmLayer)then
        do return end
    end
    local layerNum=self.layerNum + 1
    self.tmLayer=CCLayer:create()
    self.bgLayer:addChild(self.tmLayer,9)
    local function onHide()
        if(self.tmLayer and self.tmLayer.removeFromParentAndCleanup)then
            self.tmLayer:removeFromParentAndCleanup(true)
            self.tmLayer=nil
        end
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),onHide)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setAnchorPoint(ccp(0,0))
    touchDialogBg:setPosition(ccp(0,0))
    self.tmLayer:addChild(touchDialogBg)
    local bgHeight=300
    local descLb=GetTTFLabelWrap(heroVoApi:getHeroSkillDescStr(sid, self.heroVo),23,CCSizeMake(460,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    if(descLb:getContentSize().height>110)then
        bgHeight=bgHeight + descLb:getContentSize().height - 110
    end

    local panelBg=LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png",CCRect(134,100,2,1),onHide)
    panelBg:setContentSize(CCSizeMake(500,bgHeight))
    panelBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2)
    self.tmLayer:addChild(panelBg)
        
    local bgWidth = panelBg:getContentSize().width
    local bgHeight = panelBg:getContentSize().height

    local blackBg=LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    blackBg:setAnchorPoint(ccp(0.5,1))
    blackBg:setContentSize(CCSize(bgWidth-4,bgHeight-75))
    blackBg:setPosition(bgWidth/2,bgHeight-60)
    panelBg:addChild(blackBg)

    local titleLb=GetTTFLabelWrap(getlocal("hero_honor_tianmingTitle"),23,CCSizeMake(460,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    titleLb:setColor(G_ColorYellowPro)
    titleLb:setPosition(bgWidth/2,bgHeight - 25)
    panelBg:addChild(titleLb)

    local iconPic = heroVoApi:getSkillIconBySid(sid)
    local icon=CCSprite:createWithSpriteFrameName(iconPic)
    icon:setAnchorPoint(ccp(0,1))
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
        icon:setPosition(35,bgHeight - 75)
    else
        icon:setPosition(bgWidth/2-100,bgHeight - 75)
    end
    panelBg:addChild(icon)

    local nameLb=GetTTFLabelWrap(getlocal(heroSkillCfg[sid].name),23,CCSizeMake(bgWidth-70-100,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    nameLb:setAnchorPoint(ccp(0,1))
    nameLb:setPosition(icon:getPositionX()+icon:getContentSize().width+10,icon:getPositionY())
    panelBg:addChild(nameLb)

    local lvLb1=GetTTFLabel(getlocal("fightLevel",{oldLv}),25)
    lvLb1:setAnchorPoint(ccp(0,0))
    lvLb1:setPosition(nameLb:getPositionX(),icon:getPositionY()-icon:getContentSize().height+5)
    panelBg:addChild(lvLb1)

    local lvChangeLb=GetTTFLabel("→",25)
    lvChangeLb:setAnchorPoint(ccp(0,0.5))
    lvChangeLb:setColor(G_ColorGreen)
    lvChangeLb:setPosition(lvLb1:getPositionX()+lvLb1:getContentSize().width+5,lvLb1:getPositionY()+lvLb1:getContentSize().height/2)
    panelBg:addChild(lvChangeLb)

    local lvLb2=GetTTFLabel(getlocal("fightLevel",{newLv}),25)
    lvLb2:setAnchorPoint(ccp(0,0.5))
    lvLb2:setPosition(lvChangeLb:getPositionX()+lvChangeLb:getContentSize().width+5,lvChangeLb:getPositionY())
    panelBg:addChild(lvLb2)

    descLb:setAnchorPoint(ccp(0.5,1))
    descLb:setPosition(bgWidth/2,icon:getPositionY()-icon:getContentSize().height-20)
    panelBg:addChild(descLb)
end

function heroRealiseDialog:showCompleted()
    G_hideAllCommonDialog(self)
end

function heroRealiseDialog:dispose()

    G_displayAllCommonDialog()

    self.layerNum=nil
    self.heroVo=nil
    self.useMedalBtn=nil
    self.skillList=nil
    self.skillNum=0
    self.newSKillNum=0
    self.tmLayer=nil
    self.showTvNum = nil
    self.layerTb = nil
    self=nil

    G_rp("public/hero/heroHonor")
end




