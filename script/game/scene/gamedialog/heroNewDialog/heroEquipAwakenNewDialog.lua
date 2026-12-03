heroEquipAwakenNewDialog=smallDialog:new()

function heroEquipAwakenNewDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.heroVo=nil                      --当前选择的将领
    self.selectedEquipSp=nil                --选中的武器sp
    self.equipInfoBgSp=nil
    -- self.selectedIndex=selectedIndex        --当前选择的将领索引
    -- self.heroVoList=heroVoList              --所有的将领vo数组
    self.containerSp=nil
    -- self.parentDialog=parentDialog

    self.actionSp = nil
    self.mvTb=nil
    --升级箭头动画
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/accessoryImage2.plist")
    return nc
end

function heroEquipAwakenNewDialog:init(layerNum,equipIdx,selectedIndex,heroVoList,parentDialog)
    self.layerNum=layerNum
    self.equipIdx=equipIdx
    self.selectedIndex=selectedIndex
    self.heroVoList=heroVoList
    self.bgLayer=CCLayer:create()
    self.heroVo=self.heroVoList[self.selectedIndex]
    self.isTouch=false
    self.isUseAmi=true
    self.parentDialog=parentDialog

    local visibleSizeHeight = self.bgLayer:getContentSize().height
    local visibleSizeWidth = self.bgLayer:getContentSize().width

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
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)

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

function heroEquipAwakenNewDialog:refreshUI()
    self.bgLayer:removeAllChildrenWithCleanup(true)
    self:initCommon()

    local eid = heroEquipVoApi:getHeroEidList()[self.equipIdx]
    local attList2,ifMaxLv=heroEquipVoApi:getAttList(self.heroVo.hid,eid,1,self.heroVo.productOrder)
    if ifMaxLv==true then
        self:initLayerMax()
    else
        self:initLayerAwaken()
    end
    
end

function heroEquipAwakenNewDialog:initLayerAwaken()
    local visibleSizeHeight = self.bgLayer:getContentSize().height
    local visibleSizeWidth = self.bgLayer:getContentSize().width

    local iconSize = CCSizeMake(100,100)
    local eid = heroEquipVoApi:getHeroEidList()[self.equipIdx]
    local function clickIconHandler( ... )
    end
    local equipIconSp1 = heroEquipVoApi:getEquipIcon(self.heroVo.hid,iconSize,eid,clickIconHandler,nil,self.heroVo.productOrder)    
    equipIconSp1:setAnchorPoint(ccp(0.5,0.5))
    equipIconSp1:setPosition(ccp(155,visibleSizeHeight-200))
    self.bgLayer:addChild(equipIconSp1)

    local equipIconSp2 = heroEquipVoApi:getEquipIcon(self.heroVo.hid,iconSize,eid,clickIconHandler,1,self.heroVo.productOrder)    
    equipIconSp2:setAnchorPoint(ccp(0.5,0.5))
    equipIconSp2:setPosition(ccp(388,visibleSizeHeight-200))
    self.bgLayer:addChild(equipIconSp2)

    local arrow = CCSprite:createWithSpriteFrameName("hero_new_break_through_arrow.png")
    arrow:setPosition(ccp(visibleSizeWidth/2,visibleSizeHeight-200))
    self.bgLayer:addChild(arrow)

    -- 装备名称
    local equipNameLb = GetTTFLabel(heroEquipVoApi:getEquipName(self.heroVo.hid,eid),20)
    equipNameLb:setAnchorPoint(ccp(0.5,0.5))
    equipNameLb:setPosition(ccp(155,visibleSizeHeight-280))
    self.bgLayer:addChild(equipNameLb)
    local jinjieLv,maxJinjieLv,unEquipLevel=heroEquipVoApi:getJinjieLevelByEidAndIndex(self.heroVo.hid,eid,self.heroVo.productOrder)
    equipNameLb:setColor(heroEquipVoApi:getEquipNameColor(jinjieLv))

    local equipNameLb = GetTTFLabel(heroEquipVoApi:getEquipName(self.heroVo.hid,eid),20)
    equipNameLb:setAnchorPoint(ccp(0.5,0.5))
    equipNameLb:setPosition(ccp(388,visibleSizeHeight-280))
    self.bgLayer:addChild(equipNameLb)
    local jinjieLv,maxJinjieLv,unEquipLevel=heroEquipVoApi:getJinjieLevelByEidAndIndex(self.heroVo.hid,eid,self.heroVo.productOrder)
    equipNameLb:setColor(heroEquipVoApi:getEquipNameColor(jinjieLv))

    local attList1=heroEquipVoApi:getAttList(self.heroVo.hid,eid,nil,self.heroVo.productOrder)
    if attList1 and SizeOfTable(attList1)>0 then
        local index = 0
        for k,v in pairs(attList1) do

            local equipAttrNameLb1=GetTTFLabel(v["lb"][1]..":",20)
            equipAttrNameLb1:setAnchorPoint(ccp(1,0.5));
            self.bgLayer:addChild(equipAttrNameLb1)
            local propertyStr = "+"..v.value
            -- if k~="first" then
            if v["key"]~="first" then    
                propertyStr = "+"..(v.value).."%"
            end
            local equipAttrNumLb1=GetTTFLabel(propertyStr,20)
            equipAttrNumLb1:setAnchorPoint(ccp(0,0.5));
            self.bgLayer:addChild(equipAttrNumLb1)
            -- equipAttrNumLb1:setColor(G_ColorGreen)
            index=index+1  

            local temW = equipAttrNameLb1:getContentSize().width-equipAttrNumLb1:getContentSize().width
            equipAttrNameLb1:setPosition(ccp(155,visibleSizeHeight-320-25*(k-1)))
            equipAttrNumLb1:setPosition(ccp(155,visibleSizeHeight-320-25*(k-1)))


        end
    end

    local attList2=heroEquipVoApi:getAttList(self.heroVo.hid,eid,1,self.heroVo.productOrder)
    if attList2 and SizeOfTable(attList2)>0 then
        local index = 0
        for k,v in pairs(attList2) do
            local equipAttrNameLb1=GetTTFLabel(v["lb"][1]..":",20)
            equipAttrNameLb1:setAnchorPoint(ccp(1,0.5));
            self.bgLayer:addChild(equipAttrNameLb1)
            local propertyStr = "+"..v.value
            -- if k~="first" then
            if v["key"]~="first" then    
                propertyStr = "+"..(v.value).."%"
            end
            local equipAttrNumLb1=GetTTFLabel(propertyStr,20)
            equipAttrNumLb1:setAnchorPoint(ccp(0,0.5));
            self.bgLayer:addChild(equipAttrNumLb1)
            equipAttrNumLb1:setColor(G_ColorGreen)
            index=index+1  

            local temW = equipAttrNameLb1:getContentSize().width-equipAttrNumLb1:getContentSize().width
            equipAttrNameLb1:setPosition(ccp(388,visibleSizeHeight-320-25*(k-1)))
            equipAttrNumLb1:setPosition(ccp(388,visibleSizeHeight-320-25*(k-1)))
        end
    end

    local subTitleStr
    local skillOldNameStr = ""
    local skillNameStr = ""
    local skillDesStr 
    local awakenLv = heroEquipVoApi:getAwakenLevelByEidAndIndex(self.heroVo.hid,eid)
    local skillList=heroEquipVoApi:getSkillList(self.heroVo.hid,eid)
    local skillTitleColor = nil
    local skillDescColor = nil
    local skillExtraDescColor = nil
    local skillDesStrExtra = nil
    if awakenLv==0 then
        if skillList==nil then--尚未觉醒    其他装备
            subTitleStr=getlocal("equip_skill_2")
            skillDesStr=getlocal("equip_skill_desc_2")
            skillTitleColor=G_ColorGreen
        else                  --尚未觉醒    【武器】带技能
            for k,v in pairs(skillList) do
                subTitleStr=getlocal("equip_skill_1")
                local lvStr,value,isMax,skillLevel=heroVoApi:getHeroSkillLvAndValue(self.heroVo.hid,k,self.heroVo.productOrder,false,v)
                skillOldNameStr=getlocal(heroSkillCfg[k].name)
                skillNameStr=getlocal(heroSkillCfg[v].name)
                local oldValue=skillLevel*heroSkillCfg[k].attValuePerLv
                local newValue=skillLevel*heroSkillCfg[v].attValuePerLv
                if(heroSkillCfg[k].attType~="first" and heroSkillCfg[k].attType~="antifirst")then
                    oldValue=(oldValue*100).."%%"
                end
                if(heroSkillCfg[v].attType~="first" and heroSkillCfg[v].attType~="antifirst")then
                    newValue=(newValue*100).."%%"
                end
                skillDesStr=getlocal("equip_skill_desc_1",{skillOldNameStr..G_LV()..skillLevel,skillNameStr..G_LV()..skillLevel,oldValue,newValue})
                skillDesStrExtra = getlocal("equip_skill_desc_4",{skillNameStr})
            end
            -- skillDesStr=getlocal("equip_skill_desc_1")
            skillTitleColor=G_ColorBlue
            skillDescColor=G_ColorWhite
            skillExtraDescColor=G_ColorGreen

            local equipSkillLb1=GetTTFLabel(getlocal("newhero_equip_awaken_skill")..":",20)
            equipSkillLb1:setAnchorPoint(ccp(1,0.5));
            self.bgLayer:addChild(equipSkillLb1)
            -- equipSkillLb1:setColor(G_ColorGreen)
            equipSkillLb1:setPosition(ccp(155,visibleSizeHeight-320-25*(SizeOfTable(attList1))))

            local equipSkillLb2=GetTTFLabel(skillOldNameStr,20)
            equipSkillLb2:setAnchorPoint(ccp(0,0.5));
            self.bgLayer:addChild(equipSkillLb2)
            -- equipSkillLb2:setColor(G_ColorGreen)
            equipSkillLb2:setPosition(ccp(155,visibleSizeHeight-320-25*(SizeOfTable(attList1))))

            local equipSkillLb1=GetTTFLabel(getlocal("newhero_equip_awaken_skill")..":",20)
            equipSkillLb1:setAnchorPoint(ccp(1,0.5));
            self.bgLayer:addChild(equipSkillLb1)
            -- equipSkillLb1:setColor(G_ColorGreen)
            equipSkillLb1:setPosition(ccp(388,visibleSizeHeight-320-25*(SizeOfTable(attList2))))

            local equipSkillLb2=GetTTFLabel(skillNameStr,18)
            equipSkillLb2:setAnchorPoint(ccp(0,0.5));
            self.bgLayer:addChild(equipSkillLb2)
            equipSkillLb2:setColor(G_ColorGreen)
            equipSkillLb2:setPosition(ccp(388,visibleSizeHeight-320-25*(SizeOfTable(attList2))))
        end
    else
        if skillList==nil then--已觉醒 其他装备
            subTitleStr=getlocal("equip_skill_2")
            skillDesStr=getlocal("equip_skill_desc_2")
            skillTitleColor=G_ColorGreen
        else                  --已觉醒 【武器】带技能
            for k,v in pairs(skillList) do
                local lvStr,value,isMax,skillLevel=heroVoApi:getHeroSkillLvAndValue(self.heroVo.hid,v,self.heroVo.productOrder,true,k)
                skillNameStr=getlocal(heroSkillCfg[v].name)
                skillDesStr=getlocal("equip_skill_desc_4",{skillNameStr})
                skillDesStrExtra = getlocal("equip_skill_desc_3")
            end
            
            subTitleStr=getlocal("equip_awaken_title")
            -- skillDesStr=getlocal("equip_skill_desc_1")
            skillTitleColor=G_ColorYellowPro
            skillDescColor=G_ColorWhite
            skillExtraDescColor=G_ColorGreen
        end
    end

    local midTitleBg=CCSprite:createWithSpriteFrameName("hero_new_info_title_bg.png")
    midTitleBg:setAnchorPoint(ccp(0.5,0.5))
    midTitleBg:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height-443))
    self.bgLayer:addChild(midTitleBg)

    local midTitleLb = GetTTFLabel(getlocal("newhero_break_through_mid_title"),20)
    midTitleLb:setAnchorPoint(ccp(0.5,0.5))
    midTitleLb:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height-443))
    self.bgLayer:addChild(midTitleLb)
    midTitleLb:setColor(ccc3(101,227,254))

    -- 觉醒消耗的道具
    local costProp = heroEquipVoApi:getAwakenCostProp(self.heroVo.hid,eid)
    if costProp==nil then
        return
    end
    local ifCanAwaken = true
    local award = FormatItem(costProp)
    local propNum = SizeOfTable(award)
    for i=1,propNum do
        local item = award[i]
        local curNum = bagVoApi:getItemNumId(item.id)
        local needNum = item.num
        local isShowInfo = true
        if curNum<needNum then
            isShowInfo = false
        end
        local function showInfoHandler()
            if curNum<needNum then
                local function callback2()
                    --刷新当前将领装备页面
                    self.heroVo=self.heroVoList[self.selectedIndex]
                    -- self:switchHero(self.selectedIndex)

                    -- if self and self.selectedEquipSp and self["equipBgSp"..idx] then
                    --     local newX = self["equipBgSp"..idx]:getPositionX()
                    --     local newY = self["equipBgSp"..idx]:getPositionY()
                    --     self.selectedEquipSp:setPosition(ccp(newX,newY))
                    --     self:showEquipInfo(self.heroVo.hid,idx)
                    -- end
                    self:refreshUI()

                    if self and self.parentDialog then
                        --刷新将领装备页面将领列表的状态
                        self.parentDialog:refreshUI()
                    end
                end
                local challangeList,rtype=heroEquipVoApi:getPropChannelList(item.id)
                require "luascript/script/game/scene/gamedialog/heroDialog/heroEquipSmallDialog"
                smallDialog:showHeroEquipPropJumpDialog(item,curNum,needNum,challangeList,rtype,self.layerNum+1,callback2)
            end
        end
        local icon = G_getItemIcon(item,100,isShowInfo,self.layerNum+1,showInfoHandler)
        icon:ignoreAnchorPointForPosition(false)
        icon:setAnchorPoint(ccp(0.5,0.5))
        icon:setPosition(ccp(95+118*(i-1),self.bgLayer:getContentSize().height-535))
        icon:setIsSallow(false)
        icon:setTouchPriority(-(self.layerNum-1)*20-4)
        self.bgLayer:addChild(icon,1)
        icon:setTag(i)
        icon:setScale(70/icon:getContentSize().width)

        local fsize=18
        local yOffset = 0
        if G_isLongLanguage() then
            fsize=16
            yOffset = 10
        end

        local propNumLb = GetTTFLabelWrap(curNum.."/"..needNum,18,CCSize(icon:getContentSize().width, 0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
        propNumLb:setAnchorPoint(ccp(0.5,1))
        propNumLb:setPosition(ccp(95+118*(i-1),self.bgLayer:getContentSize().height-535-80-yOffset*3))
        self.bgLayer:addChild(propNumLb,2)
        if curNum<needNum then
            propNumLb:setColor(G_ColorRed)
            ifCanAwaken=false
            local function tmpFunc( ... )
                
            end
            local maskSp=LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10,10,2,2),tmpFunc)
            maskSp:setPosition(getCenterPoint(icon))
            maskSp:setScale(icon:getContentSize().width/maskSp:getContentSize().width)
            icon:addChild(maskSp)
            local addSp=LuaCCScale9Sprite:createWithSpriteFrameName("ProduceTankIconMore.png",CCRect(10,10,2,2),tmpFunc)
            addSp:setPosition(getCenterPoint(icon))
            icon:addChild(addSp,1)
        end

        local descLb = GetTTFLabelWrap(item.name,fsize,CCSize(icon:getContentSize().width, 0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
        descLb:setAnchorPoint(ccp(0.5,0.5))
        descLb:setPosition(ccp(95+118*(i-1),self.bgLayer:getContentSize().height-600-yOffset))
        self.bgLayer:addChild(descLb)
    end
    local function touchCallback2(tag,object)
        if ifCanAwaken==false then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("noenough_prop1"),28)
            return
        end
       
        local function awakenHandler(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                if sData and sData.data and sData.data.equip then
                    heroEquipVoApi:formatData(sData.data.equip)
                    -- self:showEquipInfo(self.heroVo.hid,idx)
                    -- self:initEquipIcon(idx,eid)
                    local titleStr = getlocal("equip_awaken_success")
                    require "luascript/script/game/scene/gamedialog/heroDialog/heroEquipSmallDialog"
                    smallDialog:showHeroEquipUpgradeDialog(self.heroVo.hid,eid,self.heroVo.productOrder,titleStr,self.layerNum+1)
                    -- if self and self.equipFightLb then
                    --     local fightValue=heroEquipVoApi:getEquipFight(self.heroVo.hid,self.heroVo.productOrder)
                    --     self.equipFightLb:setString(getlocal("equipFight")..fightValue)
                    -- end
                    self:refreshUI()
                    if self and self.parentDialog then
                        self.parentDialog:refreshUI()
                    end
                end
            end
        end
        socketHelper:equipAwaken(self.heroVo.hid,eid,awakenHandler)
    end
    local upgradeBtn= GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",touchCallback2,2,getlocal("awaken"),25)
    local btnMenu = CCMenu:create()
    btnMenu:addChild(upgradeBtn)
    btnMenu:alignItemsHorizontallyWithPadding(50)
    btnMenu:setTouchPriority(-(self.layerNum-1)*20-3)
    self.bgLayer:addChild(btnMenu)
    btnMenu:setPosition(ccp(visibleSizeWidth/2, visibleSizeHeight-750))
end

function heroEquipAwakenNewDialog:initLayerMax()
    local visibleSizeHeight = self.bgLayer:getContentSize().height
    local visibleSizeWidth = self.bgLayer:getContentSize().width

    local iconSize = CCSizeMake(100,100)
    local eid = heroEquipVoApi:getHeroEidList()[self.equipIdx]
    local function clickIconHandler( ... )
    end
    local equipIconSp1 = heroEquipVoApi:getEquipIcon(self.heroVo.hid,iconSize,eid,clickIconHandler,nil,self.heroVo.productOrder)    
    equipIconSp1:setAnchorPoint(ccp(0.5,0.5))
    equipIconSp1:setPosition(ccp(visibleSizeWidth/2,visibleSizeHeight-200))
    self.bgLayer:addChild(equipIconSp1)

    -- 装备名称
    local equipNameLb = GetTTFLabel(heroEquipVoApi:getEquipName(self.heroVo.hid,eid),20)
    equipNameLb:setAnchorPoint(ccp(0.5,0.5))
    equipNameLb:setPosition(ccp(visibleSizeWidth/2,visibleSizeHeight-280))
    self.bgLayer:addChild(equipNameLb)
    local jinjieLv,maxJinjieLv,unEquipLevel=heroEquipVoApi:getJinjieLevelByEidAndIndex(self.heroVo.hid,eid,self.heroVo.productOrder)
    equipNameLb:setColor(heroEquipVoApi:getEquipNameColor(jinjieLv))

    local attList1=heroEquipVoApi:getAttList(self.heroVo.hid,eid,nil,self.heroVo.productOrder)
    if attList1 and SizeOfTable(attList1)>0 then
        local index = 0
        for k,v in pairs(attList1) do

            local equipAttrNameLb1=GetTTFLabel(v["lb"][1]..":",20)
            equipAttrNameLb1:setAnchorPoint(ccp(1,0.5));
            self.bgLayer:addChild(equipAttrNameLb1)
            local propertyStr = "+"..v.value
            -- if k~="first" then
            if v["key"]~="first" then    
                propertyStr = "+"..(v.value).."%"
            end
            local equipAttrNumLb1=GetTTFLabel(propertyStr,20)
            equipAttrNumLb1:setAnchorPoint(ccp(0,0.5));
            self.bgLayer:addChild(equipAttrNumLb1)
            -- equipAttrNumLb1:setColor(G_ColorGreen)
            index=index+1  

            local temW = equipAttrNameLb1:getContentSize().width-equipAttrNumLb1:getContentSize().width
            equipAttrNameLb1:setPosition(ccp(visibleSizeWidth/2,visibleSizeHeight-320-25*(k-1)))
            equipAttrNumLb1:setPosition(ccp(visibleSizeWidth/2,visibleSizeHeight-320-25*(k-1)))


        end
    end

    local midTitleBg=CCSprite:createWithSpriteFrameName("hero_new_info_title_bg.png")
    midTitleBg:setAnchorPoint(ccp(0.5,0.5))
    midTitleBg:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height-443))
    self.bgLayer:addChild(midTitleBg)

    local midTitleLb = GetTTFLabel(getlocal("newhero_break_through_mid_title"),20)
    midTitleLb:setAnchorPoint(ccp(0.5,0.5))
    midTitleLb:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height-443))
    self.bgLayer:addChild(midTitleLb)
    midTitleLb:setColor(ccc3(101,227,254))

    local descLb=GetTTFLabel(getlocal("newhero_skill_max_title"),20)
    descLb:setAnchorPoint(ccp(0.5,0.5))
    descLb:setPosition(ccp(visibleSizeWidth/2,visibleSizeHeight-560))
    self.bgLayer:addChild(descLb)
end

function heroEquipAwakenNewDialog:initCommon()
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
    local addTx=0
    if G_isLongLanguage()==true then
        addTx=50
    end
    local titleLb=GetTTFLabel(getlocal("newhero_equip_info_title"),30)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.bgSize.width/2-addTx,self.bgSize.height-titleLb:getContentSize().height/2-25))
    self.bgLayer:addChild(titleLb,2)

    -- 背景
    local function cellClick()    
    end
    local capInSet = CCRect(20, 20, 10, 10);
    local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("hero_new_trial_down_bg.png",CCRect(5, 5, 605-5, 264-5),cellClick)
    backSprie:setContentSize(CCSizeMake(490,595))
    backSprie:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height-95))
    backSprie:setIsSallow(false)
    backSprie:setTouchPriority(-(self.layerNum-1)*20-1)
    self.bgLayer:addChild(backSprie)
    backSprie:setAnchorPoint(ccp(0.5,1))

    local upBg=CCSprite:createWithSpriteFrameName("hero_new_info_up_bg.png")
    upBg:setAnchorPoint(ccp(0.5,0.5))
    upBg:setPosition(ccp(visibleSizeWidth/2,visibleSizeHeight-250))
    self.bgLayer:addChild(upBg)
end

function heroEquipAwakenNewDialog:initPage()
    local function leftPageHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end

        PlayEffect(audioCfg.mouseClick)

        if self.selectedIndex and self.selectedIndex<=1 then
            self.selectedIndex=SizeOfTable(self.heroVoList)
        else
            self.selectedIndex=self.selectedIndex-1
        end
        self.heroVo=self.heroVoList[self.selectedIndex]
        self:switchHero()
        if self and self.parentDialog then
            self.parentDialog:refreshTabStage()
        end
    end
    local scale=1
    self.leftBtn=GetButtonItem("leftBtnGreen.png","leftBtnGreen.png","leftBtnGreen.png",leftPageHandler,11,nil,nil)
    self.leftBtn:setScale(scale)
    local leftMenu=CCMenu:createWithItem(self.leftBtn)
    leftMenu:setAnchorPoint(ccp(0.5,0.5))
    leftMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    self.containerSp:addChild(leftMenu,8)
    local posY=self.descBgSp:getPositionY()-self.descBgSp:getContentSize().height*self.descBgSpScaleY/2
    local leftBtnPos=ccp(20,posY)
    local rightBtnPos=ccp(self.containerSp:getContentSize().width-20,posY)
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
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        
        if self.selectedIndex and self.selectedIndex>=SizeOfTable(self.heroVoList) then
            self.selectedIndex=1
        else
            self.selectedIndex=self.selectedIndex+1
        end
        self.heroVo=self.heroVoList[self.selectedIndex]
        self:switchHero()
        if self and self.parentDialog then
            self.parentDialog:refreshTabStage()
        end
    end
    self.rightBtn=GetButtonItem("leftBtnGreen.png","leftBtnGreen.png","leftBtnGreen.png",rightPageHandler,11,nil,nil)
    self.rightBtn:setRotation(180)
    self.rightBtn:setScale(scale)
    local rightMenu=CCMenu:createWithItem(self.rightBtn)
    rightMenu:setAnchorPoint(ccp(0.5,0.5))
    rightMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    self.containerSp:addChild(rightMenu,9)
    if(rightBtnPos~=nil)then
        rightMenu:setPosition(rightBtnPos)
    -- else
    --     rightMenu:setPosition(ccp(px+size.width,py+size.height/2))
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

function heroEquipAwakenNewDialog:dispose()
    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("boatImage/pressedPkg/accessoryImage2.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("boatImage/pressedPkg/accessoryImage2.pvr.ccz")
    if self.mvTb then
        for k,v in pairs(self.mvTb) do
            if v and v[1] and v[2] then
                v[1]:stopAllActions()
                v[2]:stopAllActions()
            end
            v = nil
        end
        self.mvTb=nil
    end
    self.actionSp = nil
    if self.equipInfoBgSp then
        self.equipInfoBgSp:removeFromParentAndCleanup(true)
        self.equipInfoBgSp=nil
    end
    if self.containerSp then
        self.containerSp:removeFromParentAndCleanup(true)
        self.containerSp=nil
    end
    self.bgLayer:removeFromParentAndCleanup(true)
    self.layerNum=nil
    self.bgLayer=nil
    self.heroVo=nil                      --当前选择的将领
    self.selectedEquipSp=nil                --选中的武器sp
    self.selectedIndex=nil        --当前选择的将领索引
    self.heroVoList=nil              --所有的将领vo数组
    self.containerSp=nil
    self.parentDialog=nil

    self.descBgSp = nil
    self.descBgSpScaleY = nil
end