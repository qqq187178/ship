--公海领地资源分配单个成员展示面板
aDAllotDetailSDialog=smallDialog:new()

function aDAllotDetailSDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.dialogHeight=760
    nc.dialogWidth=600

    nc.allotValueLabel = nil
    nc.allotTb = {}--已分配数量
    nc.sliderTb = {} -- 存储所有的进度条

    nc.canAllotCapacity = 0 -- 可分配的资源量
    nc.hasAllotCapacity = 0 -- 已经选择分配的资源量

    G_ap("boatImage/pressedPkg/accessoryNew/accessoryImage5")
    return nc
end

function aDAllotDetailSDialog:init(memberVo,layerNum)
	self.layerNum=layerNum
	local function nilFunc()
	end

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png",CCRect(134,100,2,1),nilFunc)
    dialogBg:setContentSize(CCSizeMake(self.dialogWidth,self.dialogHeight))
    dialogBg:setTouchPriority(-(self.layerNum-1)*20-2)
    self.bgLayer=dialogBg

    self.dialogLayer=CCLayer:create()
    self.dialogLayer:addChild(self.bgLayer,2)
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)
    self:show()
    local function close()
		PlayEffect(audioCfg.mouseClick)
		return self:close()
	end
	local closeBtnItem = GetButtonItem("aD_close.png","aD_closeDown.png","aD_closeDown.png",close,nil,nil,nil)
	closeBtnItem:setPosition(0,0)
	closeBtnItem:setAnchorPoint(CCPointMake(0,0))
         
	self.closeBtn = CCMenu:createWithItem(closeBtnItem)
	self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
	self.closeBtn:setPosition(ccp(self.dialogWidth-closeBtnItem:getContentSize().width,self.dialogHeight-closeBtnItem:getContentSize().height))
	dialogBg:addChild(self.closeBtn)
    
    local titleLb=GetTTFLabel(getlocal("allianceDomain_bag_allot"),26)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-23))
    dialogBg:addChild(titleLb)
    titleLb:setColor(ccc3(183,247,255))

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),close)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)

    local fontSize = 20
    -- if G_getCurChoseLanguage()=="ru" then
    --     fontSize = 20
    -- end
    local posX = 100
    local posY = self.dialogHeight-46-10

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local nameBg = CCSprite:createWithSpriteFrameName("aD_bgLight.png")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

    nameBg:setAnchorPoint(ccp(0.5,1))
    nameBg:setPosition(ccp(self.dialogWidth/2,posY))
    dialogBg:addChild(nameBg)

    --成员名字
    local memberLb=GetTTFLabel(memberVo.name,fontSize)
    memberLb:setAnchorPoint(ccp(0.5,0.5))
    memberLb:setPosition(ccp(nameBg:getContentSize().width/2,nameBg:getContentSize().height/2 + 5))
    nameBg:addChild(memberLb)

    posY = posY - nameBg:getContentSize().height - 30

    local showResources = allianceDomainVoApi:getBaseResources()
    local allResourcesTb = allianceDomainVoApi:getAllResources("b2")
    local maxResourcesTb = {}
    for k,v in pairs(allResourcesTb) do
        maxResourcesTb[v[1]] = v[3]
    end

    -- 四种资源的所有仓库容量和
    local allCapacity = 0
    for k,v in pairs(showResources) do
        allCapacity = allCapacity + maxResourcesTb[v[1]]
    end
    -- 可分配的总量
    self.canAllotCapacity = math.floor(allCapacity*allianceCity.oneMax)

    -- --当前可分配资源
    local allotName=GetTTFLabelWrap(getlocal("allianceDomain_bag_allot2"),fontSize,CCSizeMake(self.dialogWidth/2,0),kCCTextAlignmentRight,kCCVerticalTextAlignmentCenter)
    allotName:setAnchorPoint(ccp(1,0.5))
    allotName:setPosition(ccp(self.dialogWidth/2,posY))
    dialogBg:addChild(allotName)
    allotName:setColor(ccc3(101,227,254))

    self.allotValueLabel = GetTTFLabelWrap(FormatNumber(self.canAllotCapacity-self.hasAllotCapacity),fontSize,CCSizeMake(self.dialogWidth/2,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    self.allotValueLabel:setAnchorPoint(ccp(0,0.5))
    self.allotValueLabel:setPosition(ccp(self.dialogWidth/2,posY))
    dialogBg:addChild(self.allotValueLabel)

    posY = posY - 30

    local lineSp=CCSprite:createWithSpriteFrameName("aD_line.png")
    lineSp:setScaleX(self.dialogWidth/lineSp:getContentSize().width)
    lineSp:setPosition(ccp(self.dialogWidth/2,posY))
    dialogBg:addChild(lineSp)

    local function click(hd,fn,idx)
    end
    local selectBg =LuaCCScale9Sprite:createWithSpriteFrameName("aD_black.png",CCRect(9,9,2,2),click)
    selectBg:setContentSize(CCSizeMake(self.dialogWidth-4,320))
    selectBg:ignoreAnchorPointForPosition(false)
    selectBg:setAnchorPoint(ccp(0.5,1))
    selectBg:setPosition(ccp(self.dialogWidth/2, 430))
    dialogBg:addChild(selectBg)

    local posX2,posY2=20,selectBg:getPositionY()-40

    local iconSize = 40
    for i=1,SizeOfTable(showResources) do
        local rData = showResources[i]
        local rType = rData[1]

        local rName,rPic,aType = allianceDomainVoApi:getResourceNameByType(rType)

        if(i%2~=0)then
            posX=40
            posY=posY-60
        else
            posX=dialogBg:getContentSize().width/2
        end

        local rIcon=CCSprite:createWithSpriteFrameName(rPic)
        rIcon:setScale(iconSize/rIcon:getContentSize().width)
        rIcon:setAnchorPoint(ccp(0,0.5))
        rIcon:setPosition(posX,posY)
        dialogBg:addChild(rIcon)


        local rIcon2=CCSprite:createWithSpriteFrameName(rPic)
        rIcon2:setScale(iconSize/rIcon:getContentSize().width)
        rIcon2:setAnchorPoint(ccp(0,0.5))
        rIcon2:setPosition(posX2,posY2)
        dialogBg:addChild(rIcon2)

        posX2 = posX2 + iconSize + 5

        local nameLb=GetTTFLabel(rName..":",fontSize)
        nameLb:setAnchorPoint(ccp(0,0.5))
        nameLb:setPosition(posX+60,posY)
        dialogBg:addChild(nameLb)
        nameLb:setColor(ccc3(101,227,254))

        local nameLb2=GetTTFLabel(rName..":",fontSize)
        nameLb2:setAnchorPoint(ccp(0,0.5))
        nameLb2:setPosition(posX2,posY2)
        dialogBg:addChild(nameLb2)
        nameLb2:setColor(ccc3(101,227,254))

        posX2 = posX2 + nameLb2:getContentSize().width

        local numLb=GetTTFLabel(0,fontSize)
        numLb:setAnchorPoint(ccp(0,0.5))
        numLb:setPosition(ccp(nameLb:getPositionX()+nameLb:getContentSize().width,posY))
        dialogBg:addChild(numLb)

        local oneMaxValue = maxResourcesTb[rType]
        oneMaxValue = rData[2]-oneMaxValue*allianceCity.fullLimit
        oneMaxValue = oneMaxValue<0 and 0 or oneMaxValue
        oneMaxValue = oneMaxValue>self.canAllotCapacity and self.canAllotCapacity or oneMaxValue

        local numLb2=GetTTFLabel(FormatNumber(oneMaxValue),fontSize)
        numLb2:setAnchorPoint(ccp(0,0.5))
        numLb2:setPosition(ccp(posX2,posY2))
        dialogBg:addChild(numLb2)

        local lineSp=CCSprite:createWithSpriteFrameName("aD_line.png")
        lineSp:setScaleX(self.dialogWidth/lineSp:getContentSize().width)
        lineSp:setPosition(ccp(self.dialogWidth/2,posY2 -40))
        dialogBg:addChild(lineSp)

        self.allotTb[i]={rType,0,numLb,aType}--{资源类型，已分配数量, 数量实现label}
        self:addSlider(10+i,posY2,oneMaxValue)

        posX2 = 20
        posY2 = posY2 - 80
    end
    
    --资源分配按钮
    local function onClickAllot()
        PlayEffect(audioCfg.mouseClick)

        -- 如果没分配任何资源，不能点击分配按钮
        local hasAllotNum = 0
        local needSendTb = {}
        for k,v in pairs(self.allotTb) do
            hasAllotNum = hasAllotNum + v[2]
            if v[2]>0 then
                needSendTb[k] = v
            end
        end
        if hasAllotNum<=0 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("allianceDomain_bag_allot_no"),30)
            do return end
        end

        local function allotCallBack()
            -- 刷新仓库资源
            eventDispatcher:dispatchEvent("allianceDomain.allot.refresh")
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("allianceDomain_bag_allot_tip"),30)
            self:close()
        end
        allianceDomainVoApi:allotResource(memberVo.uid,needSendTb,allotCallBack)
    end
    local fsiz=24
      if G_isLongLanguage()==true then
        fsiz=20
      end
    local allotItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",onClickAllot,2,getlocal("allianceDomain_bag_allot"),fsiz)
    local allotBtn=CCMenu:createWithItem(allotItem)
    allotBtn:setPosition(ccp(self.dialogWidth/2,55))
    allotBtn:setTouchPriority(-(layerNum-1)*20-3)
    dialogBg:addChild(allotBtn)
        
    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
end


function aDAllotDetailSDialog:addSlider(sTag,posY,maxValue)
    local function sliderTouch(handler,object)
        -- 此进度条当前滑动值
        local count = math.floor(object:getValue())
        -- 其余值为0的进度条是否还可以滑动
        local otherCanTouch = true
        -- 清空当前已经分配的资源
        self.hasAllotCapacity = 0
        -- 遍历，获得其他进度条的值的总和
        for k,v in pairs(self.allotTb) do
            if k~=(sTag-10) then
                self.hasAllotCapacity = self.hasAllotCapacity + v[2]
            end
        end
        -- 如果其他的加上此进度条当前滑动值已超过上限，则其余值为0的进度条都不可再滑动
        if (self.hasAllotCapacity+count)>=self.canAllotCapacity then
            otherCanTouch = false
        end
        -- 不可触摸
        for k,v in pairs(self.sliderTb) do
            if math.floor(v:getValue())<=0 then
                v:setEnabled(otherCanTouch)
            end
        end

        -- 如果超限，则赋值为最大
        if self.canAllotCapacity<(self.hasAllotCapacity+count) then
            count = self.canAllotCapacity-self.hasAllotCapacity
        end

        local m_numLb = self.allotTb[sTag-10][3]
        self.allotTb[sTag-10][2] = count
        m_numLb:setString(FormatNumber(count))

        if self.allotValueLabel and self.allotValueLabel.setString then
            self.allotValueLabel:setString(FormatNumber(self.canAllotCapacity-self.hasAllotCapacity-count))
        end
    end
    local spBg =CCSprite:createWithSpriteFrameName("aD_barBlack.png")
    local spPr =CCSprite:createWithSpriteFrameName("aD_barBlue.png")
    local spPr1 =CCSprite:createWithSpriteFrameName("aD_barIcon.png")
    local slider = LuaCCControlSlider:create(spBg,spPr,spPr1,sliderTouch)
    slider:setTouchPriority(-(self.layerNum-1)*20-3)
    slider:setIsSallow(true)
    slider:setMinimumValue(0)
    slider:setMaximumValue(maxValue)
    slider:setValue(0)
    local xDiff = 20
    slider:setPosition(ccp(self.dialogWidth - 160 - xDiff,posY))
    slider:setTag(sTag)
    self.bgLayer:addChild(slider)

    self.sliderTb[sTag] = slider

    local function touchAdd()
        local count = slider:getValue()+1
        slider:setValue(count)
        if self.allotValueLabel and self.allotValueLabel.setString then
            count = self.canAllotCapacity-self.hasAllotCapacity-count
            if count>=0 then
                self.allotValueLabel:setString(FormatNumber(count))
            end
        end
    end

    local function touchMinus()
        if slider:getValue()-1>0 then
            local count = slider:getValue()-1
            slider:setValue(count)
            if self.allotValueLabel and self.allotValueLabel.setString then
                count = self.canAllotCapacity-self.hasAllotCapacity-count
                if count>=0 then
                    self.allotValueLabel:setString(FormatNumber(count))
                end
            end
        end
    end

    local addSp=LuaCCSprite:createWithSpriteFrameName("acc_more_btn.png",touchAdd)
    addSp:setPosition(ccp(self.dialogWidth - 30 - xDiff,posY))
    self.bgLayer:addChild(addSp)
    addSp:setTouchPriority(-(self.layerNum-1)*20-3)

    local minusSp=LuaCCSprite:createWithSpriteFrameName("acc_less_btn.png",touchMinus)
    minusSp:setPosition(ccp(self.dialogWidth - 290 - xDiff,posY))
    self.bgLayer:addChild(minusSp)
    minusSp:setTouchPriority(-(self.layerNum-1)*20-3)
end


function aDAllotDetailSDialog:dispose()
    G_rp("boatImage/pressedPkg/accessoryNew/accessoryImage5")
    self.dialogHeight=nil
    self.dialogWidth=nil

    self.allotValueLabel = nil
    self.allotTb = nil--已分配数量
    self.sliderTb = nil -- 存储所有的进度条

    self.canAllotCapacity = 0 -- 可分配的资源量
    self.hasAllotCapacity = 0 -- 已经选择分配的资源量
    self = nil
end