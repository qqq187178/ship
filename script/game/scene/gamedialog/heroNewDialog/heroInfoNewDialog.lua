
-- heroInfoNewDialog={}--commonDialog:new()
heroInfoNewDialog=commonDialog:new()

-- function heroInfoNewDialog:new(heroVo,parent,heroVoList)
function heroInfoNewDialog:new(heroVo,parent,layerNum,selectedIndex,heroVoList)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.leftBtn=nil
    self.expandIdx={}
    self.layerNum=layerNum
    self.heroVo=heroVo
    self.parent=parent
    self.skillNum=0 --技能个数，包括当前使用的领悟的技能
    self.isUsedHonorSkill=nil --是否使用领悟技能

    self.recordPoint=nil

    self.selectedIndex=selectedIndex
    self.heroVoList=heroVoList
    return nc
end

function heroInfoNewDialog:updateSkillNum()
    self.skillNum=SizeOfTable(heroListCfg[self.heroVo.hid].skills)
    if heroVoApi:heroHonorIsOpen()==true and self.heroVo and self.heroVo.hid then
        local sid=heroVoApi:getUsedRealiseSkill(self.heroVo.hid)
        if sid then
            self.skillNum=self.skillNum+1
            self.isUsedHonorSkill=true
        else
            self.isUsedHonorSkill=false
        end
    else
        self.isUsedHonorSkill=false
    end
end

function heroInfoNewDialog:initEquipIcon()
    local pos = {
                    {110,G_VisibleSizeHeight-145},
                    {110,G_VisibleSizeHeight-245},
                    {110,G_VisibleSizeHeight-345},
                    {530,G_VisibleSizeHeight-145},
                    {530,G_VisibleSizeHeight-245},
                    {530,G_VisibleSizeHeight-345},
                }
    local function inputHandler(hd,fn,idx)
        require "luascript/script/game/scene/gamedialog/heroNewDialog/heroEquipInfoNewDialog"
        local td = heroEquipInfoNewDialog:new()
        td:init(self.heroVo,self.layerNum+1,self,idx-100,self.selectedIndex,self.heroVoList,self)
    end
    local iconSize = CCSizeMake(100,100)
    local function showEquipItem(i,v)
        local equipBgSp = heroEquipVoApi:getEquipIcon(self.heroVo.hid,iconSize,v,inputHandler,nil,self.heroVo.productOrder,3)    
        equipBgSp:setAnchorPoint(ccp(0.5,0.5))
        equipBgSp:setPosition(ccp(pos[i][1],pos[i][2]))
        self.bgLayer1:addChild(equipBgSp,7)
        equipBgSp:setTag(i+100)
        equipBgSp:setTouchPriority(-(self.layerNum-1)*20-2)
        equipBgSp:setScale(0.9)
        return equipBgSp
    end

    for i,v in pairs(heroEquipVoApi:getHeroEidList()) do
        local equipIcon=showEquipItem(i,v)

        local eid = heroEquipVoApi:getHeroEidList()[i]
        local lv,maxLv = heroEquipVoApi:getUpLevelByEidAndIndex(self.heroVo.hid,eid)
        local levelStr = "Lv:"..lv
        local equipLevelLb = GetTTFLabel(levelStr,18)
        equipLevelLb:setAnchorPoint(ccp(0,1))
        equipLevelLb:setPosition(ccp(5,100-5))
        equipIcon:addChild(equipLevelLb)
    end
end

-- function heroInfoNewDialog:init(layerNum,selectedIndex)
--     self.layerNum=layerNum
--     self.selectedIndex=selectedIndex

--     self.bgLayer=CCLayer:create()
--     self:loadingData()
--     return self.bgLayer
-- end

-- function heroInfoNewDialog:tick()
--     print(self.selectedIndex)
-- end

function heroInfoNewDialog:loadingData()
    local function tmpFunc()
    end
    local bgLayer = LuaCCScale9Sprite:createWithSpriteFrameName("panelBg.png",CCRect(168, 86, 10, 10),tmpFunc)
    bgLayer:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    bgLayer:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2)
    self.bgLayer:addChild(bgLayer)
    self.bgLayer1 = bgLayer

    self:initLeftAndRightBtn()

    self:refreshUI()
end

-- leftOrRight:1左 2右
function heroInfoNewDialog:changeHero(leftOrRight)
    self.recordPoint=nil
    self.heroVoList=heroVoApi:getHeroList()
    if(self.selectedIndex==1 and leftOrRight==1)then
        self.selectedIndex = #self.heroVoList
    elseif(self.selectedIndex==#self.heroVoList and leftOrRight==2)then
        self.selectedIndex = 1
    elseif(leftOrRight==1)then
        self.selectedIndex = self.selectedIndex - 1
    elseif(leftOrRight==2)then
        self.selectedIndex = self.selectedIndex + 1
    end
    self:refreshUI(1)
end

function heroInfoNewDialog:changeHeroByIdx(idx)
    self.heroVoList=heroVoApi:getHeroList()
    self.selectedIndex = idx
    self:refreshUI()
end

function heroInfoNewDialog:initLeftAndRightBtn()
    local function leftPageHandler()
        PlayEffect(audioCfg.mouseClick)
        self:changeHero(1)
    end
    local scale=1
    self.leftBtn=GetButtonItem("leftBtnGreen.png","leftBtnGreen.png","leftBtnGreen.png",leftPageHandler,11,nil,nil)
    self.leftBtn:setScale(scale)
    local leftMenu=CCMenu:createWithItem(self.leftBtn)
    leftMenu:setAnchorPoint(ccp(0.5,0.5))
    leftMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    self.bgLayer:addChild(leftMenu,8)
    local posY=G_VisibleSizeHeight/2
    local leftBtnPos=ccp(20,posY)
    local rightBtnPos=ccp(self.bgLayer:getContentSize().width-20,posY)
    if(leftBtnPos~=nil)then
        leftMenu:setPosition(leftBtnPos)
    end

    local posX,posY=leftMenu:getPosition()
    local posX2=posX+20

    local mvTo=CCMoveTo:create(0.5,ccp(posX,posY))
    local fadeIn=CCFadeIn:create(0.5)
    local carray=CCArray:create()
    carray:addObject(mvTo)
    carray:addObject(fadeIn)
    local spawn=CCSpawn:create(carray)

    local mvTo2=CCMoveTo:create(0.5,ccp(posX2,posY))
    local fadeOut=CCFadeOut:create(0.5)
    local carray2=CCArray:create()
    carray2:addObject(mvTo2)
    carray2:addObject(fadeOut)
    local spawn2=CCSpawn:create(carray2)

    local seq=CCSequence:createWithTwoActions(spawn2,spawn)
    leftMenu:runAction(CCRepeatForever:create(seq))

    local function rightPageHandler()
        PlayEffect(audioCfg.mouseClick)
        self:changeHero(2)
    end
    self.rightBtn=GetButtonItem("leftBtnGreen.png","leftBtnGreen.png","leftBtnGreen.png",rightPageHandler,11,nil,nil)
    self.rightBtn:setRotation(180)
    self.rightBtn:setScale(scale)
    local rightMenu=CCMenu:createWithItem(self.rightBtn)
    rightMenu:setAnchorPoint(ccp(0.5,0.5))
    rightMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    self.bgLayer:addChild(rightMenu,9)
    if(rightBtnPos~=nil)then
        rightMenu:setPosition(rightBtnPos)
    end

    local posX,posY=rightMenu:getPosition()
    local posX2=posX-20

    local mvTo=CCMoveTo:create(0.5,ccp(posX,posY))
    local fadeIn=CCFadeIn:create(0.5)
    local carray=CCArray:create()
    carray:addObject(mvTo)
    carray:addObject(fadeIn)
    local spawn=CCSpawn:create(carray)

    local mvTo2=CCMoveTo:create(0.5,ccp(posX2,posY))
    local fadeOut=CCFadeOut:create(0.5)
    local carray2=CCArray:create()
    carray2:addObject(mvTo2)
    carray2:addObject(fadeOut)
    local spawn2=CCSpawn:create(carray2)

    local seq=CCSequence:createWithTwoActions(spawn2,spawn)
    rightMenu:runAction(CCRepeatForever:create(seq))
end

function heroInfoNewDialog:refreshUI(fromChangeHero)
    if(self.tv~=nil and fromChangeHero==nil)then
        self.recordPoint=self.tv:getRecordPoint()
    end

    -- self.heroVoList=heroVoApi:getHeroList()
    self.heroVo=self.heroVoList[self.selectedIndex]
    self.heroVo=heroVoApi:getHeroByHid(self.heroVo.hid)
    self.bgLayer1:removeAllChildrenWithCleanup(true)

    -- local function close()
    --     PlayEffect(audioCfg.mouseClick)    
    --     return self:close()
    -- end
    -- local closeBtnItem = GetButtonItem("closeBtn.png","closeBtn_Down.png","closeBtn_Down.png",close,nil,nil,nil);
    -- closeBtnItem:setPosition(0, 0)
    -- closeBtnItem:setAnchorPoint(CCPointMake(0,0)) 
    -- local closeBtn = CCMenu:createWithItem(closeBtnItem)
    -- closeBtn:setTouchPriority(-(self.layerNum-1)*20-4)
    -- closeBtn:setPosition(ccp(G_VisibleSizeWidth-closeBtnItem:getContentSize().width,G_VisibleSizeHeight-closeBtnItem:getContentSize().height))
    -- self.bgLayer1:addChild(closeBtn)

    self:updateSkillNum()
    self:initLayer()
    self:initTableView()
end

-- function heroInfoNewDialog:close()
--     self.parent:close()
-- end

--设置或修改每个Tab页签
function heroInfoNewDialog:resetTab()
    local index=0
    local tabHeight=0
    for k,v in pairs(self.allTabs) do
         local  tabBtnItem=v

         if index==0 then
         tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+20,self.bgSize.height-tabBtnItem:getContentSize().height/2-80-tabHeight)
         elseif index==1 then
         tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+23+tabBtnItem:getContentSize().width,self.bgSize.height-tabBtnItem:getContentSize().height/2-80-tabHeight)
         elseif index==2 then
         tabBtnItem:setPosition(521,self.bgSize.height-tabBtnItem:getContentSize().height/2-80-tabHeight)

         end
         if index==self.selectedTabIndex then
             tabBtnItem:setEnabled(false)
         end
         index=index+1
    end

    -- self.panelLineBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-20, G_VisibleSizeHeight - 100))
    -- self.panelLineBg:setPosition(ccp(G_VisibleSizeWidth/2, self.bgLayer1:getContentSize().height/2-36))
    self:updateSkillNum()
    self:initLayer()
end

function heroInfoNewDialog:initLayer()
    -- self.panelLineBg:setVisible(false)
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local xxBkg =CCSprite:create("public/hero_new_info_up_bg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    xxBkg:setAnchorPoint(ccp(0.5,1))
    -- xxBkg:setScaleY((G_VisibleSizeHeight-190)/xxBkg:getContentSize().height)
    xxBkg:setPosition(ccp(G_VisibleSizeWidth*0.5, G_VisibleSizeHeight-87))
    self.bgLayer1:addChild(xxBkg)

    local equipOpenLv=base.heroEquipOpenLv or 30
    if(playerVoApi:getPlayerLevel()>=equipOpenLv and base.he==1)then
        self:initEquipIcon()
    end

    local function tmpFunc()
    end
    local downBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("hero_new_info_down_bg.png",CCRect(5, 5, 605-5, 651-5),tmpFunc)
    downBgSp:setContentSize(CCSizeMake(G_VisibleSizeWidth-30,G_VisibleSizeHeight-393-87))
    -- local downBgSp=CCSprite:createWithSpriteFrameName("hero_new_info_down_bg.png")
    downBgSp:setAnchorPoint(ccp(0.5,1))
    downBgSp:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-390))
    self.bgLayer1:addChild(downBgSp)

    local midTitleBg=CCSprite:createWithSpriteFrameName("hero_new_info_title_bg.png")
    midTitleBg:setAnchorPoint(ccp(0.5,1))
    midTitleBg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-395))
    self.bgLayer1:addChild(midTitleBg)

    local midTitleLb=GetTTFLabel(getlocal("newhero_hero_detail"),20)
    midTitleLb:setAnchorPoint(ccp(0.5,0.5))
    midTitleLb:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-417))
    self.bgLayer1:addChild(midTitleLb)
    midTitleLb:setColor(ccc3(101,227,254))

    local downTitleBg=CCSprite:createWithSpriteFrameName("hero_new_info_title_bg.png")
    downTitleBg:setAnchorPoint(ccp(0.5,1))
    downTitleBg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-665))
    self.bgLayer1:addChild(downTitleBg)

    local downTitleLb=GetTTFLabel(getlocal("skillTab"),20)
    downTitleLb:setAnchorPoint(ccp(0.5,0.5))
    downTitleLb:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-685))
    self.bgLayer1:addChild(downTitleLb)
    downTitleLb:setColor(ccc3(101,227,254))

    -- 英雄头像
    local heroIcon = heroVoApi:getHeroIcon(self.heroVo.hid,self.heroVo.productOrder)
    heroIcon:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-190))
    heroIcon:setTag(201)
    self.bgLayer1:addChild(heroIcon)
    heroIcon:setScale(0.8)

    local exp,per = heroVoApi:getHeroLeftExp(self.heroVo)
    local mLv=G_LV()..self.heroVo.level.."/"..G_LV()..heroCfg.heroLevel[self.heroVo.productOrder]
    -- if heroVoApi:isHeroMaxLv(self.heroVo.hid,self.heroVo.productOrder) then
    --     mLv=getlocal("alliance_lvmax")
    -- end
    local color=heroVoApi:getHeroColor(self.heroVo.productOrder)
    local sid = heroListCfg[self.heroVo.hid].fusionId
    local soulNum=heroVoApi:getSoulNumListBySid(sid)
    local soulNumStr
    if(heroListCfg[self.heroVo.hid] and heroListCfg[self.heroVo.hid].throuh[self.heroVo.productOrder] and heroListCfg[self.heroVo.hid].throuh[self.heroVo.productOrder].soul[heroListCfg[self.heroVo.hid].fusionId])then
        local throuhNum=heroListCfg[self.heroVo.hid].throuh[self.heroVo.productOrder].soul[heroListCfg[self.heroVo.hid].fusionId]
        soulNumStr = getlocal("newhero_hero_soul_num",{soulNum,throuhNum})
    else
        soulNumStr = ""--getlocal("newhero_hero_soul_num",{soulNum,0})
    end

    --UI
    local textSize=20
    if G_getCurChoseLanguage()=="de" or G_getCurChoseLanguage()=="en" or G_getCurChoseLanguage()=="ru" or G_getCurChoseLanguage()=="fr" or G_getCurChoseLanguage()=="nl" then
        textSize=20
    end
    -- 名字 等级 魂魄 经验
    local lbx=G_VisibleSizeWidth/2
    local lbTB={
        {str=getlocal(heroListCfg[self.heroVo.hid].heroName),size=textSize,pos={lbx,G_VisibleSizeHeight-287},aPos={0.5,0.5},color=color,tag=104},
        {str=mLv,size=textSize,pos={lbx,G_VisibleSizeHeight-325},aPos={0.5,0.5},tag=101},
        {str=soulNumStr,size=textSize,pos={lbx,G_VisibleSizeHeight-360},aPos={0.5,0.5},tag=103},
        -- {str=getlocal("upgradeExpRequired",{exp}),size=textSize,pos={lbx,G_VisibleSizeHeight-270},aPos={0.5,0.5},tag=102},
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
        self.bgLayer1:addChild(strLb)
        if v.tag~=nil then
          strLb:setTag(v.tag)
        end
    end

    local atb=heroVoApi:getAddBuffTb(self.heroVo)
    -- 中间七个属性
    local tb={  
                atk={icon="attributeARP.png",lb={getlocal("dmg"),}},
                hlp={icon="attributeArmor.png",lb={getlocal("hlp"),}},
                hit={icon="skill_01.png",lb={getlocal("sample_skill_name_101"),}},
                eva={icon="skill_02.png",lb={getlocal("sample_skill_name_102"),}},
                cri={icon="skill_03.png",lb={getlocal("sample_skill_name_103"),}},
                res={icon="skill_04.png",lb={getlocal("sample_skill_name_104"),}},
                first={icon="positiveHead.png",lb={getlocal("firstValue"),}},
            }
    self.adTb = {}
    for k,v in pairs(heroListCfg[self.heroVo.hid].heroAtt) do
        table.insert( self.adTb, k )
    end

    local temH = 80-5
    local temY = 270
    local equipOpenLv=base.heroEquipOpenLv or 30
    if base.he==1 and playerVoApi:getPlayerLevel()>=equipOpenLv then
        local newAllAttList={}
        self.equipAttList,newAllAttList = heroEquipVoApi:getAttListByHid(self.heroVo.hid,nil,self.heroVo.productOrder)
        for k,v in pairs(newAllAttList) do
            local ifHas = false
            for kk,vv in pairs(self.adTb) do
                if vv==v.key then
                    ifHas=true
                    break
                end
            end
            if ifHas==false then
                table.insert( self.adTb, v.key )
            end
        end
        self.lbTb2={}
        temH=55-5
        temY=285
    end

    self.lbTb1={}
    local fsize = 40
    if G_getCurChoseLanguage() ~="cn" and G_getCurChoseLanguage() ~="tw"then
        fsize=35
    end
    for i=1,#self.adTb do 
        -- 属性图标 
        local attackSp = CCSprite:createWithSpriteFrameName(tb[self.adTb[i]].icon)
        if self.adTb[i]=="first" then
            attackSp=GetBgIcon(tb[self.adTb[i]].icon,nil,nil,55)
        end
        local iconScale= 45/attackSp:getContentSize().width
        attackSp:setAnchorPoint(ccp(0,0.5))
        local width=i%2
        local chanWidth=230
        if width==0 then
            width=2
            chanWidth=chanWidth+30-20+10
        end
        attackSp:setPosition(ccp(-180+chanWidth*width+20,self.bgLayer1:getContentSize().height-temY-math.ceil(i/2)*temH-145))
        self.bgLayer1:addChild(attackSp,2)
        attackSp:setScale(iconScale)

        -- 属性名字
        local strLb1=GetTTFLabel(tb[self.adTb[i]].lb[1],fsize)
        if self.adTb[i]=="first" then
            strLb1=GetTTFLabel(tb[self.adTb[i]].lb[1],fsize-10)
        end
        strLb1:setAnchorPoint(ccp(0,0.5))
        strLb1:setPosition(ccp(attackSp:getContentSize().width+10,attackSp:getContentSize().height/2))
        attackSp:addChild(strLb1)

        -- 属性基础数值
        local strLb2
        if atb[self.adTb[i]] then
            strLb2=GetTTFLabel("+"..atb[self.adTb[i]].."%",fsize)
            strLb2:setAnchorPoint(ccp(0,0.5))
            strLb2:setPosition(ccp(attackSp:getContentSize().width+10+strLb1:getContentSize().width+5,attackSp:getContentSize().height/2))
            attackSp:addChild(strLb2)
            self.lbTb1[i]=strLb2
        end

        -- 属性增加数值
        local equipOpenLv=base.heroEquipOpenLv or 30
        if base.he==1 and playerVoApi:getPlayerLevel()>=equipOpenLv and self.equipAttList and SizeOfTable(self.equipAttList) then
            if self.equipAttList[self.adTb[i]] then
                local strLb3=GetTTFLabel("+"..self.equipAttList[self.adTb[i]].value.."%",fsize)
                if self.adTb[i]=="first" then
                    strLb3=GetTTFLabel("+"..self.equipAttList[self.adTb[i]].value,fsize-10)
                end
                strLb3:setAnchorPoint(ccp(0,0.5))
                if strLb2 then
                    strLb3:setPosition(ccp(strLb2:getPositionX()+strLb2:getContentSize().width+5,attackSp:getContentSize().height/2))
                else
                    strLb3:setPosition(ccp(attackSp:getContentSize().width+10+strLb1:getContentSize().width+5,attackSp:getContentSize().height/2))
                    strLb1:setColor(G_ColorGreen)
                end
                attackSp:addChild(strLb3)
                self.lbTb2[i]=strLb3
                strLb3:setColor(G_ColorGreen)
            end
        end
    end

    --判断如果是满级为突破按钮 如果不是为升级按钮 会做不同的操作
    local function callBack()
        if self.heroVo.level<heroCfg.heroLevel[self.heroVo.productOrder] then
            self:showUpgradeOrUpgrade2()
        else
            if(heroVoApi:heroHonorIsOpen() and heroVoApi:checkCanHonor(self.heroVo))then
                -- heroVoApi:showHonorTaskDialog(self.heroVo,self.layerNum+1,self)
                require "luascript/script/game/scene/gamedialog/heroNewDialog/heroHonorTaskNewDialog"
                local td = heroHonorTaskNewDialog:new()
                td:init(self.heroVo,self.layerNum+1,self)
            else
                if self.heroVo.productOrder>=math.min(playerVoApi:getMaxLvByKey("unlockThroughLevel"),4) then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("throughMaxLv"),30)
                    do
                        return
                    end
                end
                -- require "luascript/script/game/scene/gamedialog/heroNewDialog/heroBreakthroughNewDialog"
                -- local td=heroBreakthroughNewDialog:new(self.heroVo,self,self.layerNum+1)
                -- local tbArr={}
                -- local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("heroBreakthrough"),true,self.layerNum+1)
                -- sceneGame:addChild(dialog,self.layerNum+1)

                require "luascript/script/game/scene/gamedialog/heroNewDialog/heroBreakthroughNewDialog"
                local td = heroBreakthroughNewDialog:new()
                td:init(self.heroVo,self.layerNum+1,self)
            end
        end
    end

    local heroStr = getlocal("breakthrough")
    if self.heroVo.level<heroCfg.heroLevel[self.heroVo.productOrder] then
        heroStr = getlocal("upgradeBuild")
    elseif(heroVoApi:heroHonorIsOpen() and heroVoApi:checkCanHonor(self.heroVo))then
        heroStr = getlocal("hero_honor_doHonor")
    end

    local okItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",callBack,nil,heroStr,25)
    okItem:setScale(0.9)
    local okBtn=CCMenu:createWithItem(okItem)
    okBtn:setTouchPriority(-(self.layerNum-1)*20-4)
    okBtn:setAnchorPoint(ccp(1,0.5))
    okBtn:setTag(202)
    self.bgLayer1:addChild(okBtn)

    -- 将领突破到红色品质不能再突破的的时候隐藏突破按钮
    if (self.heroVo.level<heroCfg.heroLevel[self.heroVo.productOrder]) and not(heroVoApi:heroHonorIsOpen() and heroVoApi:checkCanHonor(self.heroVo)) and self.heroVo.productOrder>=math.min(playerVoApi:getMaxLvByKey("unlockThroughLevel"),4) then
        okBtn:setPosition(ccp(10000, 50))
    else
        okBtn:setPosition(ccp(self.bgLayer1:getContentSize().width/2,50))
    end

    local curHero=heroVoApi:getCurrentHonorHero()
    if(curHero and curHero.hid==self.heroVo.hid)then
        G_addRectFlicker(okItem,2.2,1)
    else
        G_removeFlicker(okItem)
    end
end

function heroInfoNewDialog:refresh()
    self.heroVo=heroVoApi:getHeroByHid(self.heroVo.hid)
    local str=G_LV()..self.heroVo.level.."/"..G_LV()..heroCfg.heroLevel[self.heroVo.productOrder]
    if heroVoApi:isHeroMaxLv(self.heroVo.hid,self.heroVo.productOrder) then
        str=getlocal("alliance_lvmax")
    end
    local lb=self.bgLayer1:getChildByTag(101)
    lb=tolua.cast(lb,"CCLabelTTF")
    lb:setString(str)

    local color=heroVoApi:getHeroColor(self.heroVo.productOrder)
    local lb=self.bgLayer1:getChildByTag(104)
    lb=tolua.cast(lb,"CCLabelTTF")
    lb:setColor(color)

    local exp,per=heroVoApi:getHeroLeftExp(self.heroVo)
    -- self.timerSprite:setPercentage(per)
    local str2=getlocal("upgradeExpRequired",{exp})
    local lb2=self.bgLayer1:getChildByTag(102)
    lb2=tolua.cast(lb2,"CCLabelTTF")
    lb2:setString(str2)

    local atb1=heroVoApi:getAddBuffTb(self.heroVo)
    for i=1,SizeOfTable(self.lbTb1) do
        local lb= tolua.cast(self.lbTb1[i],"CCLabelTTF")
        lb:setString("+"..atb1[self.adTb[i]].."%")
    end
    self:updateSkillNum()
    local recordPoint=self.tv:getRecordPoint()
    self.tv:reloadData()
    self.tv:recoverToRecordPoint(recordPoint)
    if self.bgLayer1:getChildByTag(201)~=nil then
        local sp=self.bgLayer1:getChildByTag(201)
        sp:removeFromParentAndCleanup(true)
    end
    local heroIcon = heroVoApi:getHeroIcon(self.heroVo.hid,self.heroVo.productOrder)
    heroIcon:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-190))
    heroIcon:setTag(201)
    self.bgLayer1:addChild(heroIcon)
    heroIcon:setScale(0.8)

    if self.bgLayer1:getChildByTag(202)~=nil then
        local sp=self.bgLayer1:getChildByTag(202)
        sp:removeFromParentAndCleanup(true)
    end
    --判断如果是满级为突破按钮 如果不是为升级按钮 会做不同的操作
    local function callBack()
        if self.heroVo.level<heroCfg.heroLevel[self.heroVo.productOrder] then
            self:showUpgradeOrUpgrade2()
        else
            if(heroVoApi:heroHonorIsOpen() and heroVoApi:checkCanHonor(self.heroVo))then
                -- heroVoApi:showHonorTaskDialog(self.heroVo,self.layerNum+1,self)
                require "luascript/script/game/scene/gamedialog/heroNewDialog/heroHonorTaskNewDialog"
                local td = heroHonorTaskNewDialog:new()
                td:init(self.heroVo,self.layerNum+1,self)
            else
                if self.heroVo.productOrder>=math.min(playerVoApi:getMaxLvByKey("unlockThroughLevel"),4) then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("throughMaxLv"),30)
                    do
                        return
                    end
                end
                -- require "luascript/script/game/scene/gamedialog/heroNewDialog/heroBreakthroughNewDialog"
                -- local td=heroBreakthroughNewDialog:new(self.heroVo,self,self.layerNum+1)
                -- local tbArr={}
                -- local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("heroBreakthrough"),true,self.layerNum+1)
                -- sceneGame:addChild(dialog,self.layerNum+1)

                require "luascript/script/game/scene/gamedialog/heroNewDialog/heroBreakthroughNewDialog"
                local td = heroBreakthroughNewDialog:new()
                td:init(self.heroVo,self.layerNum+1,self)
            end
        end
    end

    local heroStr = getlocal("breakthrough")
    if self.heroVo.level<heroCfg.heroLevel[self.heroVo.productOrder] then
        heroStr = getlocal("upgradeBuild")
    elseif(heroVoApi:heroHonorIsOpen() and heroVoApi:checkCanHonor(self.heroVo))then
        heroStr = getlocal("hero_honor_doHonor")
    end

    local okItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",callBack,nil,heroStr,25)
    local okBtn=CCMenu:createWithItem(okItem)
    okBtn:setTouchPriority(-(self.layerNum-1)*20-4)
    okBtn:setAnchorPoint(ccp(1,0.5))
    okBtn:setTag(202)
    self.bgLayer1:addChild(okBtn)

    -- 将领突破到红色品质不能再突破的的时候隐藏突破按钮
    if (self.heroVo.level>=heroCfg.heroLevel[self.heroVo.productOrder]) and not(heroVoApi:heroHonorIsOpen() and heroVoApi:checkCanHonor(self.heroVo)) and self.heroVo.productOrder>=math.min(playerVoApi:getMaxLvByKey("unlockThroughLevel"),4) then
        okBtn:setPosition(ccp(10000, 60))
    else
        okBtn:setPosition(ccp(self.bgLayer1:getContentSize().width/2,60))
    end
end

--设置对话框里的tableView
function heroInfoNewDialog:initTableView()
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(560,self.bgLayer1:getContentSize().height-715-110),nil)
    self.bgLayer1:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(40,110))
    self.bgLayer1:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)

    if(self.recordPoint==nil)then
        self.recordPoint = self.tv:getRecordPoint()
    else
        self.tv:recoverToRecordPoint(self.recordPoint)
    end
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function heroInfoNewDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.skillNum
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize=CCSizeMake(400,100)
        return tmpSize
   elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local isShowHonorSkill=false
        if self.skillNum==idx+1 and self.isUsedHonorSkill==true then
            isShowHonorSkill=true
        end

        local rect = CCRect(0, 0, 50, 50);
        local capInSet = CCRect(20, 20, 10, 10);
        local function cellClick(hd,fn,idx)
            --return self:cellClick(idx)
        end
        local hei=100
        -- 背景
        local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("hero_new_trial_down_bg.png",CCRect(5, 5, 605-5, 264-5),cellClick)
        backSprie:setContentSize(CCSizeMake(self.bgLayer1:getContentSize().width-60, hei))
        backSprie:ignoreAnchorPointForPosition(false);
        backSprie:setAnchorPoint(ccp(0,0));
        backSprie:setTag(1000+idx)
        backSprie:setIsSallow(false)
        backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
        cell:addChild(backSprie,1)
        backSprie:setOpacity(0)

        local sid
        if isShowHonorSkill==true then
            sid=heroVoApi:getUsedRealiseSkill(self.heroVo.hid)
        else
            sid=heroListCfg[self.heroVo.hid].skills[idx+1][1]
        end
        -- 技能图标
        local iconStr,addStr= heroVoApi:getSkillIconBySid(sid)
        local icon = CCSprite:createWithSpriteFrameName(iconStr)
        icon:setAnchorPoint(ccp(0.5,0.5))
        icon:setScale(0.8)
        icon:setPosition(ccp(60,backSprie:getContentSize().height/2))
        backSprie:addChild(icon,4)
        if addStr ~= nil then
            local addIcon = CCSprite:createWithSpriteFrameName(addStr)
            addIcon:setAnchorPoint(ccp(1,0))
            addIcon:setPosition(ccp(icon:getContentSize().width -2,2))
            icon:addChild(addIcon)
        end

        local menuItem1
        local menu1
        -- 升级/领悟按钮
        if isShowHonorSkill==true then
            local function touch2( ... )
                if self.tv:getIsScrolled()==true then
                    do
                        return
                    end
                end
                -- require "luascript/script/game/scene/gamedialog/heroNewDialog/heroRealiseNewDialog"
                -- local td=heroRealiseNewDialog:new(self.heroVo,self.layerNum+1,self)
                -- local tbArr={}
                -- local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("hero_honor_realise"),true,self.layerNum+1)
                -- sceneGame:addChild(dialog,self.layerNum+1)

                require "luascript/script/game/scene/gamedialog/heroNewDialog/heroRealiseNewDialog"
                local td = heroRealiseNewDialog:new()
                td:init(self.heroVo,self.layerNum+1,self)
            end
            menuItem1 = GetButtonItem("hero_switch1.png","hero_switch2.png","hero_switch2.png",touch2,11,nil,nil)
            menuItem1:setScaleX(545/menuItem1:getContentSize().width)
            menuItem1:setScaleY(100/menuItem1:getContentSize().height)
            menuItem1:setOpacity(0)
            menu1 = CCMenu:createWithItem(menuItem1);
            menu1:setPosition(ccp(G_VisibleSizeWidth/2,backSprie:getContentSize().height/2));
            menu1:setTouchPriority(-(self.layerNum-1)*20-2);
            backSprie:addChild(menu1,3);
        else
            local function touch1( ... )
                if self.tv:getIsScrolled()==true then
                    do
                        return
                    end
                end

                require "luascript/script/game/scene/gamedialog/heroNewDialog/heroSkillUpgradeNewDialog"
                local td = heroSkillUpgradeNewDialog:new()
                local sid=heroListCfg[self.heroVo.hid].skills[idx+1][1]
                td:init(self.heroVo,sid,self.layerNum+1,self,idx+1)
            end
            menuItem1 = GetButtonItem("BtnUp.png","BtnUp_Down.png","BtnUp_Down.png",touch1,10,nil,nil)
            menuItem1:setScaleX(545/menuItem1:getContentSize().width)
            menuItem1:setScaleY(100/menuItem1:getContentSize().height)
            menuItem1:setOpacity(0)
            menu1 = CCMenu:createWithItem(menuItem1);
            menu1:setPosition(ccp(G_VisibleSizeWidth/2,backSprie:getContentSize().height/2));
            menu1:setTouchPriority(-(self.layerNum-1)*20-2);
            backSprie:addChild(menu1,3);
        end

        -- 技能名字/说明
        local lvStr,value,isMax,skillLevel
        if isShowHonorSkill==true then
            lvStr,value,isMax,skillLevel = heroVoApi:getHeroHonorSkillLvAndValue(self.heroVo.hid,sid,self.heroVo.productOrder)
        else
            lvStr,value,isMax,skillLevel = heroVoApi:getHeroSkillLvAndValue(self.heroVo.hid,sid,self.heroVo.productOrder)
            if isMax then
                -- menuItem1:setEnabled(false)
            end
        end

        if isShowHonorSkill==false and self.heroVo.skill[sid]==nil and equipCfg[self.heroVo.hid]["e1"].awaken.skill then
            local awakenSkill=equipCfg[self.heroVo.hid]["e1"].awaken.skill
            if awakenSkill[sid] then
              sid=awakenSkill[sid]
            end
        end
        local color=G_ColorWhite
        if skillLevel then
            color=heroVoApi:getSkillColorByLv(skillLevel)
        end
        local fsize=20
        local yOffset = 0
        if G_isLongLanguage() then
            fsize=18
            yOffset = 10
        end
        local lbTB={
            {str=getlocal(heroSkillCfg[sid].name)..lvStr,size=fsize,pos={130,backSprie:getContentSize().height-20+yOffset},aPos={0,0.5},color=color},
            {str=getlocal(heroSkillCfg[sid].des,{value}),size=fsize,pos={130,backSprie:getContentSize().height-33+yOffset},aPos={0,1},},
        }
        local text1Lb,text2Lb
        for k,v in pairs(lbTB) do
            local strLb
            if(k==1)then
                strLb=GetTTFLabel(v.str,v.size)
                text1Lb = strLb
            else
                strLb=GetTTFLabelWrap(v.str,v.size,CCSizeMake(425,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                text2Lb = strLb
            end
            if v.aPos then
                strLb:setAnchorPoint(ccp(v.aPos[1],v.aPos[2]))
            end
            if v.color then
                strLb:setColor(v.color)
            end
            strLb:setPosition(ccp(v.pos[1],v.pos[2]-8))
            backSprie:addChild(strLb)
        end

        if idx+1>self.heroVo.productOrder then
            if isShowHonorSkill==true then
            else
                -- menuItem1:setEnabled(false)
            end
            local unlockDesc=GetTTFLabel("("..getlocal("starUnlock",{idx+1})..")",fsize)
            unlockDesc:setColor(ccc3(249,78,65))
            unlockDesc:setAnchorPoint(ccp(0.5,0.5))
            -- unlockDesc:setPosition(ccp(text1Lb:getPositionX()+text1Lb:getContentSize().width,text1Lb:getPositionY()))
            unlockDesc:setPosition(ccp(backSprie:getContentSize().width/2,backSprie:getContentSize().height/2))
            backSprie:addChild(unlockDesc,6)

            text1Lb:setColor(ccc3(112,148,163))
            text2Lb:setColor(ccc3(112,148,163))

            local titleBg=LuaCCScale9Sprite:createWithSpriteFrameName("allianceHeaderBg.png",CCRect(20, 20, 10, 10),function ()end)
            titleBg:setContentSize(CCSizeMake(titleBg:getContentSize().width,unlockDesc:getContentSize().height+10))
            titleBg:setScaleX((G_VisibleSizeWidth-60)/titleBg:getContentSize().width)
            titleBg:setPosition(ccp((G_VisibleSizeWidth-60)/2,backSprie:getContentSize().height/2))
            backSprie:addChild(titleBg,5)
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

function heroInfoNewDialog:refreshTv()
    self.heroVo=heroVoApi:getHeroByHid(self.heroVo.hid)
    self:updateSkillNum()
    local recordPoint=self.tv:getRecordPoint()
    self.tv:reloadData()
    self.tv:recoverToRecordPoint(recordPoint)
end

--点击tab页签 idx:索引
function heroInfoNewDialog:tabClick(idx)
    PlayEffect(audioCfg.mouseClick)
    
    for k,v in pairs(self.allTabs) do
        if v:getTag()==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx
            self:tabClickColor(idx)
            self:doUserHandler()
            self:getDataByType(idx)
        else
            v:setEnabled(true)
        end
    end
    self:resetForbidLayer()
end

function heroInfoNewDialog:showUpgradeOrUpgrade2()
    if base.bs==1 then
        local function showUpgrade2()
            -- require "luascript/script/game/scene/gamedialog/heroDialog/heroUpgrade2Dialog"
            -- local td=heroUpgrade2Dialog:new(self.heroVo,self,self.layerNum+1)
            -- local tbArr={}
            -- local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("heroUpgrade"),true,self.layerNum+1)
            -- sceneGame:addChild(dialog,self.layerNum+1)

            require "luascript/script/game/scene/gamedialog/heroNewDialog/heroUpgradeNewDialog"
            local td = heroUpgradeNewDialog:new()
            td:init(self.heroVo,self.layerNum+1,self)
        end
        showUpgrade2()
    else
        require "luascript/script/game/scene/gamedialog/heroDialog/heroUpgradeDialog"
        local td=heroUpgradeDialog:new(self.heroVo,self,self.layerNum+1)

        local tbArr={}
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("heroUpgrade"),true,self.layerNum+1)
        sceneGame:addChild(dialog,self.layerNum+1)
    end
   
end

function heroInfoNewDialog:dispose()
    if self.parent and self.parent.refresh then
        self.parent:refresh()
    end
    self.recordPoint=nil
    self.expandIdx=nil
    self.skillNum=0
    self.isUsedHonorSkill=nil
    self=nil
end




