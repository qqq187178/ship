heroEquipUpgradeNewDialog=smallDialog:new()

function heroEquipUpgradeNewDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.heroVo=nil                      --当前选择的将领
    self.selectedEquipSp=nil                --选中的武器sp
    self.equipInfoBgSp=nil
    -- self.selectedIndex=selectedIndex        --当前选择的将领索引
    -- self.heroVoList=heroVoList              --所有的将领vo数组
    self.containerSp=nil
    self.equipLevelLb=nil
    self.isPlaying=false                    --是否在播放动画
    -- self.parentDialog=parentDialog

    --远征勋章
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/expeditionImage.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/hero/heroUpgradeImages.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/accessoryImage2.plist")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    return nc
end

function heroEquipUpgradeNewDialog:init(layerNum,equipIdx,selectedIndex,heroVoList,parentDialog)
    self.layerNum=layerNum
    self.equipIdx=equipIdx
    self.selectedIndex=selectedIndex
    self.heroVoList=heroVoList
    self.bgLayer=CCLayer:create()
    self.heroVo=self.heroVoList[self.selectedIndex]
    self.heroVo=heroVoApi:getHeroByHid(self.heroVo.hid)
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

function heroEquipUpgradeNewDialog:refreshUI()
    self.bgLayer:removeAllChildrenWithCleanup(true)
    self:initCommon()

    local eid = heroEquipVoApi:getHeroEidList()[self.equipIdx]
    local lv,maxLv = heroEquipVoApi:getUpLevelByEidAndIndex(self.heroVo.hid,eid)
    if lv>=maxLv then
        self:initLayerMaxLv()
    else
        self:initLayer()
        self:initTableView()
    end
    -- 设置按钮
    self:showBtns()
end

function heroEquipUpgradeNewDialog:initCommon()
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

function heroEquipUpgradeNewDialog:initLayerMaxLv()
    local visibleSizeHeight = self.bgLayer:getContentSize().height
    local visibleSizeWidth = self.bgLayer:getContentSize().width

    local eid = heroEquipVoApi:getHeroEidList()[self.equipIdx]
    local jinjieLv1,maxJinjieLv,unEquipLevel=heroEquipVoApi:getJinjieLevelByEidAndIndex(self.heroVo.hid,eid,self.heroVo.productOrder)
    if(jinjieLv1==9)then
        local function inputHandler(hd,fn,idx)
        end
        local iconSize = CCSizeMake(100,100)
        local function showEquipItem(i,v)
            local equipBgSp = heroEquipVoApi:getEquipIcon(self.heroVo.hid,iconSize,v,inputHandler,nil,self.heroVo.productOrder,1)    
            equipBgSp:setAnchorPoint(ccp(0.5,0.5))
            equipBgSp:setPosition(ccp(visibleSizeWidth/2,visibleSizeHeight-200))
            self.bgLayer:addChild(equipBgSp,7)
            equipBgSp:setTag(i+100)
            equipBgSp:setTouchPriority(-(self.layerNum-1)*20-2)
        end

        for i,v in pairs(heroEquipVoApi:getHeroEidList()) do
            if(i==self.equipIdx)then
                showEquipItem(i,v)
            end
        end

        local eid = heroEquipVoApi:getHeroEidList()[self.equipIdx]
        -- 装备名称
        local equipNameLb = GetTTFLabel(heroEquipVoApi:getEquipName(self.heroVo.hid,eid),20)
        equipNameLb:setAnchorPoint(ccp(0.5,0.5))
        equipNameLb:setPosition(ccp(visibleSizeWidth/2,visibleSizeHeight-280))
        self.bgLayer:addChild(equipNameLb)
        local jinjieLv,maxJinjieLv,unEquipLevel=heroEquipVoApi:getJinjieLevelByEidAndIndex(self.heroVo.hid,eid,self.heroVo.productOrder)
        equipNameLb:setColor(heroEquipVoApi:getEquipNameColor(jinjieLv))

        local eid = heroEquipVoApi:getHeroEidList()[self.equipIdx]
        local lv,maxLv = heroEquipVoApi:getUpLevelByEidAndIndex(self.heroVo.hid,eid)
        -- 当前属性名字
        local strLb1=GetTTFLabel(getlocal("RankScene_level")..":",18)
        strLb1:setAnchorPoint(ccp(1,0.5))
        strLb1:setPosition(ccp(visibleSizeWidth/2,visibleSizeHeight-320))
        self.bgLayer:addChild(strLb1)
        -- 当前属性数值
        local strLb2=GetTTFLabel(lv,18)
        strLb2:setAnchorPoint(ccp(0,0.5))
        strLb2:setPosition(ccp(visibleSizeWidth/2,visibleSizeHeight-320))
        self.bgLayer:addChild(strLb2)

        local attList=heroEquipVoApi:getAttList(self.heroVo.hid,eid,nil,self.heroVo.productOrder)
        if attList and SizeOfTable(attList)>0 then
            for k,v in pairs(attList) do
                local name = v["lb"][1]..":"
                local propertyStr = v.value
                if v["key"]~="first" then    
                    propertyStr = (v.value).."%"
                end
                
                -- 当前属性名字
                local strLb1=GetTTFLabel(name,18)
                strLb1:setAnchorPoint(ccp(1,0))
                strLb1:setPosition(ccp(visibleSizeWidth/2,visibleSizeHeight-355-25*(k-1)))
                self.bgLayer:addChild(strLb1)

                -- 当前属性数值
                local strLb2=GetTTFLabel(" +"..propertyStr,18)
                strLb2:setAnchorPoint(ccp(0,0))
                strLb2:setPosition(ccp(visibleSizeWidth/2,visibleSizeHeight-355-25*(k-1)))
                self.bgLayer:addChild(strLb2)
            end
        end

        local descLb=GetTTFLabel(getlocal("newhero_skill_max_title"),20)
        descLb:setAnchorPoint(ccp(0.5,0.5))
        descLb:setPosition(ccp(visibleSizeWidth/2,visibleSizeHeight-560))
        self.bgLayer:addChild(descLb)
    else
        local function inputHandler(hd,fn,idx)
        end
        local iconSize = CCSizeMake(100,100)
        local function showEquipItem(i,v)
            local equipBgSp = heroEquipVoApi:getEquipIcon(self.heroVo.hid,iconSize,v,inputHandler,nil,self.heroVo.productOrder,1)    
            equipBgSp:setAnchorPoint(ccp(0.5,0.5))
            equipBgSp:setPosition(ccp(155,visibleSizeHeight-200))
            self.bgLayer:addChild(equipBgSp,7)
            equipBgSp:setTag(i+100)
            equipBgSp:setTouchPriority(-(self.layerNum-1)*20-2)
            
            local equipBgSp = heroEquipVoApi:getEquipIcon(self.heroVo.hid,iconSize,v,inputHandler,nil,self.heroVo.productOrder,1,1)    
            equipBgSp:setAnchorPoint(ccp(0.5,0.5))
            equipBgSp:setPosition(ccp(388,visibleSizeHeight-200))
            self.bgLayer:addChild(equipBgSp,7)
            equipBgSp:setTag(i+100)
            equipBgSp:setTouchPriority(-(self.layerNum-1)*20-2)
        end

        for i,v in pairs(heroEquipVoApi:getHeroEidList()) do
            if(i==self.equipIdx)then
                showEquipItem(i,v)
            end
        end

        local eid = heroEquipVoApi:getHeroEidList()[self.equipIdx]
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
        equipNameLb:setColor(heroEquipVoApi:getEquipNameColor(jinjieLv+1))

        local arrow = CCSprite:createWithSpriteFrameName("hero_new_break_through_arrow.png")
        arrow:setPosition(ccp(visibleSizeWidth/2,visibleSizeHeight-200))
        self.bgLayer:addChild(arrow)

        local eid = heroEquipVoApi:getHeroEidList()[self.equipIdx]
        local lv,maxLv = heroEquipVoApi:getUpLevelByEidAndIndex(self.heroVo.hid,eid)
        -- 当前属性名字
        local strLb1=GetTTFLabel(getlocal("RankScene_level")..":",18)
        strLb1:setAnchorPoint(ccp(1,0.5))
        strLb1:setPosition(ccp(155,visibleSizeHeight-320))
        self.bgLayer:addChild(strLb1)
        -- 当前属性数值
        local strLb2=GetTTFLabel(lv,18)
        strLb2:setAnchorPoint(ccp(0,0.5))
        strLb2:setPosition(ccp(155,visibleSizeHeight-320))
        self.bgLayer:addChild(strLb2)

        local attList=heroEquipVoApi:getAttList(self.heroVo.hid,eid,nil,self.heroVo.productOrder)
        if attList and SizeOfTable(attList)>0 then
            for k,v in pairs(attList) do
                local name = v["lb"][1]..":"
                local propertyStr = v.value
                if v["key"]~="first" then    
                    propertyStr = (v.value).."%"
                end
                
                -- 当前属性名字
                local strLb1=GetTTFLabel(name,18)
                strLb1:setAnchorPoint(ccp(1,0))
                strLb1:setPosition(ccp(155,visibleSizeHeight-355-25*(k-1)))
                self.bgLayer:addChild(strLb1)

                -- 当前属性数值
                local strLb2=GetTTFLabel(" +"..propertyStr,18)
                strLb2:setAnchorPoint(ccp(0,0))
                strLb2:setPosition(ccp(155,visibleSizeHeight-355-25*(k-1)))
                self.bgLayer:addChild(strLb2)
            end
        end

        local eid = heroEquipVoApi:getHeroEidList()[self.equipIdx]
        local lv,maxLv = heroEquipVoApi:getUpLevelByEidAndIndex(self.heroVo.hid,eid)
        -- 当前属性名字
        local strLb1=GetTTFLabel(getlocal("RankScene_level")..":",18)
        strLb1:setAnchorPoint(ccp(1,0.5))
        strLb1:setPosition(ccp(388,visibleSizeHeight-320))
        self.bgLayer:addChild(strLb1)
        -- 当前属性数值
        local strLb2=GetTTFLabel(lv,18)
        strLb2:setAnchorPoint(ccp(0,0.5))
        strLb2:setPosition(ccp(388,visibleSizeHeight-320))
        self.bgLayer:addChild(strLb2)

        local attList=heroEquipVoApi:getAttList(self.heroVo.hid,eid,1,self.heroVo.productOrder)
        if attList and SizeOfTable(attList)>0 then
            for k,v in pairs(attList) do
                local name = v["lb"][1]..":"
                local propertyStr = v.value
                if v["key"]~="first" then    
                    propertyStr = (v.value).."%"
                end
                
                -- 当前属性名字
                local strLb1=GetTTFLabel(name,18)
                strLb1:setAnchorPoint(ccp(1,0))
                strLb1:setPosition(ccp(388,visibleSizeHeight-355-25*(k-1)))
                self.bgLayer:addChild(strLb1)

                -- 当前属性数值
                local strLb2=GetTTFLabel(" +"..propertyStr,18)
                strLb2:setAnchorPoint(ccp(0,0))
                strLb2:setPosition(ccp(388,visibleSizeHeight-355-25*(k-1)))
                self.bgLayer:addChild(strLb2)
            end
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

    -- 进阶消耗的道具
    local costProp = heroEquipVoApi:getJinjieCostProp(self.heroVo.hid,eid,self.heroVo.productOrder)
    if costProp==nil then
        return
    end

    local pointValue = -1
    if self.equipIdx==3 or self.equipIdx==6 then
    --     local award = FormatItem(costProp)
    --     if award then
    --         local propname = award[1].name 
    --         local upgradeDescStr = getlocal("equip_upgrade_cost1",{heroEquipVoApi:getEquipName(self.heroVo.hid,eid),propname})
    --         upgradeDescStr=upgradeDescStr.."\n"..getlocal("get_equipXp_channel"..self.equipIdx)
    --         local upgradeDescLb = GetTTFLabelWrap(upgradeDescStr,18,CCSize(self.bgLayer:getContentSize().width-40, 0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    --         upgradeDescLb:setAnchorPoint(ccp(0.5,0))
    --         upgradeDescLb:setPosition(ccp(visibleSizeWidth/2,visibleSizeHeight-680))
    --         self.bgLayer:addChild(upgradeDescLb)
    --     end

        if eid=="e5" then
            pointValue=arenaVoApi:getPoint()
        elseif eid=="e6" then
            pointValue=expeditionVoApi:getPoint()
        end  
    end

    local award = FormatItem(costProp)
    local propNum = SizeOfTable(award)
    local function sortA(a,b)
        if a and b and a.id and b.id then
            return a.id < b.id
        end
    end
    table.sort( award, sortA )
    
    for i,v in pairs(award) do
        local item = v
        local curNum = bagVoApi:getItemNumId(item.id)
        if(pointValue>=0)then
            curNum = pointValue
        end
        local needNum = item.num
        local isShowInfo = true
        if curNum<needNum then
            isShowInfo = false
        end
        local function showInfoHandler()
            if(self.equipIdx==3 or self.equipIdx==6)then
                return 
            end
            local function callback2()
                --刷新当前将领装备页面
                self:refreshUI()

                if self and self.parentDialog then
                    --刷新将领装备页面将领列表的状态
                    self.parentDialog:refreshUI()
                end
            end

            if curNum<needNum then
                local challangeList,rtype=heroEquipVoApi:getPropChannelList(item.id)
                if #challangeList>0 then
                    require "luascript/script/game/scene/gamedialog/heroDialog/heroEquipSmallDialog"
                    smallDialog:showHeroEquipPropJumpDialog(item,curNum,needNum,challangeList,rtype,self.layerNum+1,callback2)
                end
            end
        end
        local icon = G_getItemIcon(item,100,isShowInfo,self.layerNum+1,showInfoHandler)
        icon:ignoreAnchorPointForPosition(false)
        icon:setAnchorPoint(ccp(0.5,0.5))
        icon:setPosition(ccp(95+118*(i-1),self.bgLayer:getContentSize().height-535))
        icon:setIsSallow(false)
        icon:setTouchPriority(-(self.layerNum-1)*20-2)
        self.bgLayer:addChild(icon,1)
        icon:setTag(i)
        icon:setScale(70/icon:getContentSize().width)

        local propNumLb = GetTTFLabelWrap(curNum.."/"..needNum,18,CCSize(icon:getContentSize().width, 0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
        propNumLb:setAnchorPoint(ccp(0.5,1))
        propNumLb:setPosition(ccp(95+118*(i-1),self.bgLayer:getContentSize().height-535-110))
        self.bgLayer:addChild(propNumLb,2)
        if curNum<needNum then
            propNumLb:setColor(G_ColorRed)
            if( self.equipIdx~=3 and self.equipIdx~=6 )then
                self.ifCanJinjie=false
                local function tmpFunc( ... )
                    -- body
                end
                local maskSp=LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10,10,2,2),tmpFunc)
                maskSp:setPosition(getCenterPoint(icon))
                maskSp:setScale(icon:getContentSize().width/maskSp:getContentSize().width)
                icon:addChild(maskSp)
                local addSp=LuaCCScale9Sprite:createWithSpriteFrameName("ProduceTankIconMore.png",CCRect(10,10,2,2),tmpFunc)
                addSp:setPosition(getCenterPoint(icon))
                icon:addChild(addSp,1)
            end
        end

        local fsize=18
        local yOffset = 0
        if G_isLongLanguage() then
            fsize=16
            yOffset = 10
        end
        
        local descLb = GetTTFLabelWrap(item.name,fsize,CCSize(icon:getContentSize().width, 0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
        descLb:setAnchorPoint(ccp(0.5,0.5))
        descLb:setPosition(ccp(95+118*(i-1),self.bgLayer:getContentSize().height-600-yOffset))
        self.bgLayer:addChild(descLb)
    end
end

function heroEquipUpgradeNewDialog:initLayer()
    local visibleSizeHeight = self.bgLayer:getContentSize().height
    local visibleSizeWidth = self.bgLayer:getContentSize().width

    local function inputHandler(hd,fn,idx)
    end
    local iconSize = CCSizeMake(100,100)
    local function showEquipItem(i,v)
        local equipBgSp = heroEquipVoApi:getEquipIcon(self.heroVo.hid,iconSize,v,inputHandler,nil,self.heroVo.productOrder,1)    
        equipBgSp:setAnchorPoint(ccp(0.5,0.5))
        equipBgSp:setPosition(ccp(visibleSizeWidth/2,visibleSizeHeight-240))
        self.bgLayer:addChild(equipBgSp,7)
        equipBgSp:setTag(i+100)
        equipBgSp:setTouchPriority(-(self.layerNum-1)*20-2)
        return equipBgSp
    end

    for i,v in pairs(heroEquipVoApi:getHeroEidList()) do
        if(i==self.equipIdx)then
            local equipIcon=showEquipItem(i,v)
            self.equipBgSp=equipIcon
        end
    end

    local eid = heroEquipVoApi:getHeroEidList()[self.equipIdx]
    -- 装备名称
    local equipNameLb = GetTTFLabel(heroEquipVoApi:getEquipName(self.heroVo.hid,eid),20)
    equipNameLb:setAnchorPoint(ccp(0.5,0.5))
    equipNameLb:setPosition(ccp(visibleSizeWidth/2,visibleSizeHeight-315-10))
    self.bgLayer:addChild(equipNameLb)
    local jinjieLv,maxJinjieLv,unEquipLevel=heroEquipVoApi:getJinjieLevelByEidAndIndex(self.heroVo.hid,eid,self.heroVo.productOrder)
    equipNameLb:setColor(heroEquipVoApi:getEquipNameColor(jinjieLv))
end

function heroEquipUpgradeNewDialog:showCurrentExp()
    local visibleSizeHeight = self.bgLayer:getContentSize().height
    local visibleSizeWidth = self.bgLayer:getContentSize().width
    local eid = heroEquipVoApi:getHeroEidList()[self.equipIdx]
    local upCostItemArr,xpValue,needXpNum,xpname = heroEquipVoApi:getUpCostProp(self.heroVo.hid,eid)    
    -- 拥有数量
    local hasLb = GetTTFLabel(getlocal("propOwned"),20)
    hasLb:setAnchorPoint(ccp(0,0.5))
    hasLb:setPosition(ccp(30,visibleSizeHeight-120))
    self.bgLayer:addChild(hasLb,3)

    local xpIconPic
    if eid=="e5" then
        xpIconPic="icon_exp_e2.png"
    elseif eid=="e6" then
        xpIconPic="icon_exp_e3.png"
    else
        xpIconPic="icon_exp_e1.png"
    end
    -- 代币图标
    local xpIconSp1=CCSprite:createWithSpriteFrameName(xpIconPic)
    xpIconSp1:setPosition(ccp(35+hasLb:getContentSize().width+10,visibleSizeHeight-120))
    self.bgLayer:addChild(xpIconSp1,3)
    xpIconSp1:setScale(0.5)

    -- 文字描述
    self.upgradeTitleLb = GetTTFLabel(xpValue,20)
    self.upgradeTitleLb:setAnchorPoint(ccp(0,0.5))
    self.upgradeTitleLb:setPosition(ccp(10+hasLb:getContentSize().width+10+xpIconSp1:getContentSize().width*0.5,visibleSizeHeight-120))
    self.bgLayer:addChild(self.upgradeTitleLb,3)
end

--设置对话框里的tableView
function heroEquipUpgradeNewDialog:initTableView()
    -- 当前经验
    self:showCurrentExp()
    self.adTb = {}
    for k,v in pairs(heroListCfg[self.heroVo.hid].heroAtt) do
        table.insert( self.adTb, k )
    end

    local visibleSizeHeight = self.bgLayer:getContentSize().height
    local visibleSizeWidth = self.bgLayer:getContentSize().width

    -- 背景
    local function cellClick()    
    end
    local capInSet = CCRect(20, 20, 10, 10);
    local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("hero_new_trial_down_bg.png",CCRect(5, 5, 605-5, 264-5),cellClick)
    backSprie:setContentSize(CCSizeMake(210,200+50))
    backSprie:setPosition(ccp(30,visibleSizeHeight-402))
    backSprie:setIsSallow(false)
    backSprie:setTouchPriority(-(self.layerNum-1)*20-1)
    self.bgLayer:addChild(backSprie)
    backSprie:setAnchorPoint(ccp(0,1))

    -- 背景
    local function cellClick()    
    end
    local capInSet = CCRect(20, 20, 10, 10);
    local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("hero_new_trial_down_bg.png",CCRect(5, 5, 605-5, 264-5),cellClick)
    backSprie:setContentSize(CCSizeMake(210,200+50))
    backSprie:setPosition(ccp(296,visibleSizeHeight-402))
    backSprie:setIsSallow(false)
    backSprie:setTouchPriority(-(self.layerNum-1)*20-1)
    self.bgLayer:addChild(backSprie)
    backSprie:setAnchorPoint(ccp(0,1))

    local midArrow=CCSprite:createWithSpriteFrameName("hero_new_level_up_arrow.png")
    midArrow:setAnchorPoint(ccp(0.5,0.5))
    midArrow:setPosition(ccp(visibleSizeWidth/2,visibleSizeHeight-508))
    self.bgLayer:addChild(midArrow)

    local midLeftTitleLb=GetTTFLabel(getlocal("newhero_level_up_cur"),20)
    midLeftTitleLb:setAnchorPoint(ccp(0.5,0.5))
    midLeftTitleLb:setPosition(ccp(130,visibleSizeHeight-420))
    self.bgLayer:addChild(midLeftTitleLb)
    -- midLeftTitleLb:setColor(ccc3(101,227,254))

    local midRightTitleLb=GetTTFLabel(getlocal("newhero_level_up_next"),20)
    midRightTitleLb:setAnchorPoint(ccp(0.5,0.5))
    midRightTitleLb:setPosition(ccp(402,visibleSizeHeight-420))
    self.bgLayer:addChild(midRightTitleLb)
    -- midRightTitleLb:setColor(ccc3(101,227,254))

    local function callBack(...)
       return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(456,145+50),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(40,visibleSizeHeight-590-50))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function heroEquipUpgradeNewDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        local eid = heroEquipVoApi:getHeroEidList()[self.equipIdx]
        local attList=heroEquipVoApi:getAttList(self.heroVo.hid,eid,nil,self.heroVo.productOrder)
        return SizeOfTable(attList)+1
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize=CCSizeMake(600,45)
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local fontSizes=18
        local xOffset = 0
        if G_isLongLanguage()==true then
            fontSizes=16
            xOffset = 30
        end 
        
        if idx == 0 then
            local eid = heroEquipVoApi:getHeroEidList()[self.equipIdx]
            local lv,maxLv = heroEquipVoApi:getUpLevelByEidAndIndex(self.heroVo.hid,eid)
            local levelStr = getlocal("RankScene_level")..":"..lv.."/"..maxLv
            -- 当前属性名字
            local strLb1=GetTTFLabel(getlocal("RankScene_level")..":",fontSizes)
            strLb1:setAnchorPoint(ccp(0,0))
            strLb1:setPosition(ccp(5,cell:getContentSize().height))
            cell:addChild(strLb1)

            -- 当前属性数值
            local strLb2=GetTTFLabel(lv,fontSizes)
            strLb2:setAnchorPoint(ccp(0,0))
            strLb2:setPosition(ccp(5+strLb1:getContentSize().width,cell:getContentSize().height))
            cell:addChild(strLb2)

            -- 满级属性
            local strLb4=GetTTFLabel("/"..maxLv,fontSizes)
            strLb4:setAnchorPoint(ccp(0,0))
            strLb4:setPosition(ccp(136+xOffset,cell:getContentSize().height))
            cell:addChild(strLb4)

            -- 属性变化
            local strNameLb=GetTTFLabel(getlocal("RankScene_level")..":",fontSizes)
            strNameLb:setAnchorPoint(ccp(0,0))
            strNameLb:setPosition(ccp(276,cell:getContentSize().height))
            cell:addChild(strNameLb)

            local nextLv=lv+1
            local strLb3=GetTTFLabel(nextLv,fontSizes)
            strLb3:setAnchorPoint(ccp(0,0))
            strLb3:setPosition(ccp(276+strNameLb:getContentSize().width,cell:getContentSize().height))
            strLb3:setColor(G_ColorGreen)
            cell:addChild(strLb3)
        else
            local eid = heroEquipVoApi:getHeroEidList()[self.equipIdx]
            local equipLv,equipMaxLv = heroEquipVoApi:getUpLevelByEidAndIndex(self.heroVo.hid,eid)
            local attList=heroEquipVoApi:getAttList(self.heroVo.hid,eid,nil,self.heroVo.productOrder)
            local attListPlus=heroEquipVoApi:getAttList(self.heroVo.hid,eid,nil,self.heroVo.productOrder,equipLv+1)
            local attListMax=heroEquipVoApi:getAttList(self.heroVo.hid,eid,nil,self.heroVo.productOrder,equipMaxLv)
            if attList and SizeOfTable(attList)>0 then
                for k,v in pairs(attList) do
                    if(k==idx)then
                        local name = v["lb"][1]..":"
                        local propertyStr = v.value
                        local propertyStrPlus = attListPlus[k].value
                        local propertyStrMax = attListMax[k].value
                        if v["key"]~="first" then    
                            propertyStr = (v.value).."%"
                            propertyStrPlus = attListPlus[k].value.."%"
                            propertyStrMax = attListMax[k].value.."%"
                        end
                        
                        -- 当前属性名字
                        local strLb1=GetTTFLabel(name,fontSizes)
                        strLb1:setAnchorPoint(ccp(0,0))
                        strLb1:setPosition(ccp(5,cell:getContentSize().height))
                        cell:addChild(strLb1)

                        -- 当前属性数值
                        local strLb2=GetTTFLabel(propertyStr,fontSizes)
                        strLb2:setAnchorPoint(ccp(0,0))
                        strLb2:setPosition(ccp(5+strLb1:getContentSize().width,cell:getContentSize().height))
                        cell:addChild(strLb2)

                        -- 满级属性
                        local strLb4=GetTTFLabel("/"..propertyStrMax,fontSizes)
                        strLb4:setAnchorPoint(ccp(0,0))
                        strLb4:setPosition(ccp(136+xOffset,cell:getContentSize().height))
                        -- strLb4:setColor(G_ColorGreen)
                        cell:addChild(strLb4)
                        -- strLb4:setScale(iconScale)

                        local strNameLb=GetTTFLabel(name,fontSizes)
                        strNameLb:setAnchorPoint(ccp(0,0))
                        strNameLb:setPosition(ccp(276,cell:getContentSize().height))
                        cell:addChild(strNameLb)

                        local strLb3=GetTTFLabel(propertyStrPlus,fontSizes)
                        strLb3:setAnchorPoint(ccp(0,0))
                        strLb3:setPosition(ccp(276+strNameLb:getContentSize().width,cell:getContentSize().height))
                        strLb3:setColor(G_ColorGreen)
                        cell:addChild(strLb3)
                    end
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
       
    end
end

function heroEquipUpgradeNewDialog:showBtns()
    local eid = heroEquipVoApi:getHeroEidList()[self.equipIdx]
    local lv,maxLv = heroEquipVoApi:getUpLevelByEidAndIndex(self.heroVo.hid,eid)
    local jinjieLv1,maxJinjieLv,unEquipLevel=heroEquipVoApi:getJinjieLevelByEidAndIndex(self.heroVo.hid,eid,self.heroVo.productOrder)
    if(jinjieLv1==9 and lv>=maxLv)then
        return
    end

    local visibleSizeHeight = self.bgLayer:getContentSize().height
    local visibleSizeWidth = self.bgLayer:getContentSize().width

    local eid = heroEquipVoApi:getHeroEidList()[self.equipIdx]
    local xpIconPic
    if eid=="e5" then
        xpIconPic="icon_exp_e2.png"
    elseif eid=="e6" then
        xpIconPic="icon_exp_e3.png"
    else
        xpIconPic="icon_exp_e1.png"
    end

    local eid = heroEquipVoApi:getHeroEidList()[self.equipIdx]
    local lv,maxLv = heroEquipVoApi:getUpLevelByEidAndIndex(self.heroVo.hid,eid)
    local isCommonUpgrade
    if lv>=maxLv then
        isCommonUpgrade=false
    else
        isCommonUpgrade=true
    end

    if isCommonUpgrade==true then
        local function touchCallback(tag,object)
            local upCostItemArr2,xpValue2,needXpNum2,xpname2 = heroEquipVoApi:getUpCostProp(self.heroVo.hid,eid)
            if tonumber(needXpNum2)>tonumber(xpValue2) then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("noenough_equipXp",{xpname2}),28)
                return
            end
            if self.isPlaying==true then
                return
            end
            local function upgradeHandler(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    if sData and sData.data and sData.data.equip then
                        local oldLv = heroEquipVoApi:getUpLevelByEidAndIndex(self.heroVo.hid,eid)
                        heroEquipVoApi:formatData(sData.data.equip)
                        local newLv,maxLv2 = heroEquipVoApi:getUpLevelByEidAndIndex(self.heroVo.hid,eid)

                        -- local playNum = newLv-oldLv
                        -- if playNum>1 then
                        --     local index = 1
                        --     local function playActionHandler( ... )
                        --         if (oldLv+index)>newLv then
                        --             return
                        --         end
                        --         if newLv>=maxLv2 and (oldLv+index)==newLv then
                        --             self:showEquipInfo(idx,isCommonEquip)    
                        --         else
                        --             self:refreshInfo(eid,isCommonUpgrade,(oldLv+index),playActionHandler)
                        --         end
                        --         index=index+1       
                        --     end
                        --     self:refreshInfo(eid,isCommonUpgrade,(oldLv+index),playActionHandler)
                        -- else
                        --     if newLv>=maxLv2 then
                        --         self:showEquipInfo(idx,isCommonEquip)
                        --     else
                        --         self:refreshInfo(eid,isCommonUpgrade,newLv)
                        --     end
                        -- end
                        -- self:initEquipIcon(idx,eid)

                        self:refreshUI()
                        if tag==20 then
                        else
                            self:upgradeSuccess()
                        end

                        if self and self.parentDialog then
                            self.parentDialog:refreshUI()
                        end
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("equip_grow_success"),28)
                    end
                end
            end
            if tag==20 then
                socketHelper:equipUpgrade(self.heroVo.hid,eid,2,upgradeHandler)
            else
                socketHelper:equipUpgrade(self.heroVo.hid,eid,1,upgradeHandler)
            end
        end
        -- 强化按钮
        local strSize2 = 22
        if G_getCurChoseLanguage() =="cn" or G_getCurChoseLanguage() =="ja" or G_getCurChoseLanguage() =="ko" or G_getCurChoseLanguage() =="tw" then
            strSize2 =25
        end
        local btnMenu = CCMenu:create()
        local xpIconPx=self.bgLayer:getContentSize().width/2
        local upgradeBtn= GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",touchCallback,2,getlocal("super_weapon_rebuildAuto"),25)
        btnMenu:addChild(upgradeBtn)
        upgradeBtn:setTag(20)
        xpIconPx=self.bgLayer:getContentSize().width/7*5-20
        local upgradeAllBtn= GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",touchCallback,2,getlocal("super_weapon_rebuild"),strSize2,11)
        btnMenu:addChild(upgradeAllBtn)
        upgradeAllBtn:setTag(21)
        
        btnMenu:alignItemsHorizontallyWithPadding(50)
        btnMenu:setTouchPriority(-(self.layerNum-1)*20-3)
        self.bgLayer:addChild(btnMenu)
        btnMenu:setPosition(ccp(self.bgLayer:getContentSize().width/2, 55))

        -- 需要代币数量
        local upCostItemArr,xpValue,needXpNum,xpname = heroEquipVoApi:getUpCostProp(self.heroVo.hid,eid)   
        for k,v in pairs(upCostItemArr) do
            local xpIconSp=CCSprite:createWithSpriteFrameName(xpIconPic)
            xpIconSp:setPosition(ccp(xpIconPx,95))
            self.bgLayer:addChild(xpIconSp)
            xpIconSp:setAnchorPoint(ccp(1,0))
            xpIconSp:setScale(0.4)

            local exValueLb = GetTTFLabelWrap(v.num.."",23,CCSize(150, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)    
            exValueLb:setAnchorPoint(ccp(0,0))
            exValueLb:setPosition(ccp(xpIconPx,95))
            self.bgLayer:addChild(exValueLb)
            if xpValue<v.num then
                exValueLb:setColor(G_ColorRed)
            end
        end

        local lv,maxLv = heroEquipVoApi:getUpLevelByEidAndIndex(self.heroVo.hid,eid)
        local upCostItemArr,xpValue,needXpNum,xpname = heroEquipVoApi:getUpCostProp(self.heroVo.hid,eid,maxLv)   
        local totalExp = heroEquipVoApi:getUpToLvCostProp(self.heroVo.hid,eid,maxLv)
        for k,v in pairs(upCostItemArr) do
            -- 一键代币
            local xpIconTotalSp=CCSprite:createWithSpriteFrameName(xpIconPic)
            xpIconTotalSp:setPosition(ccp(150,95))
            self.bgLayer:addChild(xpIconTotalSp)
            xpIconTotalSp:setAnchorPoint(ccp(1,0))
            xpIconTotalSp:setScale(0.4)

            local exValueTotalLb = GetTTFLabelWrap(totalExp,23,CCSize(150, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)    
            exValueTotalLb:setAnchorPoint(ccp(0,0))
            exValueTotalLb:setPosition(ccp(150,95))
            self.bgLayer:addChild(exValueTotalLb)
            if xpValue<totalExp then
                exValueTotalLb:setColor(G_ColorRed)
            end
        end
    else
        local function touchCallback2(tag,object)
            if self.isPlaying==true then
                return
            end

            --判断能不能进阶
            local canAdvance,errorCode = heroEquipVoApi:checkIfCanUpOrJinjie(self.heroVo.hid,eid,self.heroVo.productOrder)
            if canAdvance == false then
                if(errorCode==3 or errorCode==4)then
                    smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("backstage9033"),nil,self.layerNum + 1)
                else
                    smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("backstage18002"),nil,self.layerNum + 1)
                end
                return
            end

            -- 进阶消耗的道具
            local costProp = heroEquipVoApi:getJinjieCostProp(self.heroVo.hid,eid,self.heroVo.productOrder)
            local award = FormatItem(costProp)
            local propNum = SizeOfTable(award)
            local function sortA(a,b)
                if a and b and a.id and b.id then
                    return a.id < b.id
                end
            end
            table.sort( award, sortA )

            local ifCanJinjie = true
            for i,v in pairs(award) do
                local item = v
                local curNum = bagVoApi:getItemNumId(item.id)
                local needNum = item.num
                if self.equipIdx==3 or self.equipIdx==6 then
                    local pointValue = -1
                    if eid=="e5" then
                        pointValue=arenaVoApi:getPoint()
                    elseif eid=="e6" then
                        pointValue=expeditionVoApi:getPoint()
                    end  

                    if pointValue<needNum then
                        ifCanJinjie=false
                        break
                    end
                else
                    if curNum<needNum then
                        ifCanJinjie=false
                        break
                    end
                end
            end

            if ifCanJinjie==false then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("noenough_prop1"),28)
                return
            end


            local function advanceHandler(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    if sData and sData.data and sData.data.equip then
                        heroEquipVoApi:formatData(sData.data.equip)
                        -- local lv3,maxLv3 = heroEquipVoApi:getUpLevelByEidAndIndex(self.heroVo.hid,eid)
                        -- if lv3<maxLv3 then
                        --     self:showEquipInfo(idx,isCommonEquip)
                        -- end
                        -- self:initEquipIcon(idx,eid)
                        self:refreshUI()
                        if self and self.parentDialog then
                            self.parentDialog:refreshUI()
                        end
                        --装备进阶成功后，弹出进阶弹板
                        local titleStr = getlocal("equip_upgrade_success")
                        require "luascript/script/game/scene/gamedialog/heroDialog/heroEquipSmallDialog"
                        smallDialog:showHeroEquipUpgradeDialog(self.heroVo.hid,eid,self.heroVo.productOrder,titleStr,self.layerNum+1,nil,true)
                    end
                end
            end
            socketHelper:equipAdvance(self.heroVo.hid,eid,advanceHandler)
        end
        local upgradeBtn= GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",touchCallback2,2,getlocal("super_weapon_lvUp"),25)
        local btnMenu = CCMenu:create()
        btnMenu:addChild(upgradeBtn)
        btnMenu:alignItemsHorizontallyWithPadding(50)
        btnMenu:setTouchPriority(-(self.layerNum-1)*20-3)
        self.bgLayer:addChild(btnMenu)
        btnMenu:setPosition(ccp(visibleSizeWidth/2, visibleSizeHeight-750))
    end
end


function heroEquipUpgradeNewDialog:upgradeSuccess()
    local eid = heroEquipVoApi:getHeroEidList()[self.equipIdx]
    local lv,maxLv = heroEquipVoApi:getUpLevelByEidAndIndex(self.heroVo.hid,eid)
    if lv>=maxLv then
        return
    end

    local visibleSizeHeight = self.bgLayer:getContentSize().height
    local visibleSizeWidth = self.bgLayer:getContentSize().width

    local frameName="hero_upgrade_1.png"
    local maxNum,spScale,addX,addY
    maxNum = 15
    spScale = 3
    addX = 15
    addY = 15

    local nameStr,frame
    local animArr = CCArray:create()
    local playSpeed = 0.1
    for kk=1,maxNum do
        nameStr="hero_upgrade_"..kk..".png"
        frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
        animArr:addObject(frame)
    end

    local successSp=CCSprite:createWithSpriteFrameName(frameName)
    successSp:setAnchorPoint(ccp(0.5,0.5))
    successSp:setScale(spScale*80/100)

    self.bgLayer:addChild(successSp)
    successSp:setPosition(ccp(visibleSizeWidth/2+addX,visibleSizeHeight-240+addY))

    local animation=CCAnimation:createWithSpriteFrames(animArr)
    animation:setDelayPerUnit(playSpeed)
    local animate=CCAnimate:create(animation)

    local function removeSuccessSp()
        successSp:stopAllActions()
        successSp:removeFromParentAndCleanup(true)
        successSp = nil
    end
    local clearFun = CCCallFuncN:create(removeSuccessSp)

    local acArr = CCArray:create()
    acArr:addObject(animate)
    acArr:addObject(clearFun)

    successSp:runAction(CCSequence:create(acArr))
end

function heroEquipUpgradeNewDialog:dispose()
    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/expeditionImage.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/expeditionImage.png")

    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("boatImage/pressedPkg/accessoryImage2.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("boatImage/pressedPkg/accessoryImage2.pvr.ccz")

    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/hero/heroUpgradeImages.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/hero/heroUpgradeImages.pvr.ccz")
    
    if self.equipInfoBgSp then
        self.equipInfoBgSp:removeFromParentAndCleanup(true)
        self.equipInfoBgSp=nil
    end
    if self.containerSp then
        self.containerSp:removeFromParentAndCleanup(true)
        self.containerSp=nil
    end
    self.bgLayer:removeFromParentAndCleanup(true)
    self.parentDialog=nil
    self.layerNum=nil
    self.bgLayer=nil
    self.equipLevelLb=nil
    self.isPlaying=false                    --是否在播放动画

    self.heroVo=nil                      --当前选择的将领
    self.selectedEquipSp=nil                --选中的武器sp
    self.selectedIndex=nil        --当前选择的将领索引
    self.heroVoList=nil              --所有的将领vo数组
    self.parentDialog=parentDialog
    
    self.descBgSp = nil
    self.descBgSpScaleY = nil
end