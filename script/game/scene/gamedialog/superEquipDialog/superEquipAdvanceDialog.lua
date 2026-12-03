
-- 超级装备进阶面板
superEquipAdvanceDialog=commonDialog:new()

function superEquipAdvanceDialog:new(tabIndex)
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    nc.selectedTabIndex = tabIndex>3 and 0 or tabIndex
    nc.layer1 = nil -- 白装
    nc.layer2 = nil -- 绿装
    nc.layer3 = nil -- 蓝装
    nc.layer4 = nil -- 紫装
    nc.autoAddHander = nil    
	return nc
end

function superEquipAdvanceDialog:resetTab()
    local index = 0
    local tabBtnItem
    local tabLb
    local posY = self.bgSize.height-115
    for k,v in pairs(self.allTabs) do
        tabBtnItem=v
        if index==0 then
            tabBtnItem:setPosition(ccp(100,posY))
            tabLb = tolua.cast(tabBtnItem:getChildByTag(31),"CCLabelTTF")
            if tabLb then
                tabLb:setColor(G_ColorWhite)
            end
        elseif index==1 then
            tabBtnItem:setPosition(ccp(248,posY))
            tabLb = tolua.cast(tabBtnItem:getChildByTag(31),"CCLabelTTF")
            if tabLb then
                tabLb:setColor(G_ColorEquipGreen)
            end
        elseif index==2 then
            tabBtnItem:setPosition(ccp(394,posY))
            tabLb = tolua.cast(tabBtnItem:getChildByTag(31),"CCLabelTTF")
            if tabLb then
                tabLb:setColor(G_ColorEquipBlue)
            end
        elseif index==3 then
            tabBtnItem:setPosition(ccp(540,posY))
            tabLb = tolua.cast(tabBtnItem:getChildByTag(31),"CCLabelTTF")
            if tabLb then
                tabLb:setColor(G_ColorEquipPurple)
            end
        end
        local yscale = 55/tabBtnItem:getContentSize().height
        tabBtnItem:setScaleY(yscale)
        tabBtnItem:setPosition(ccp(tabBtnItem:getPositionX(),tabBtnItem:getPositionY()+3))
        local tabBtnLabel=tolua.cast(tabBtnItem:getChildByTag(31),"CCLabelTTF")
        if tabBtnLabel then
            tabBtnLabel:setScaleY(1/yscale)
            tabBtnLabel:setScaleX(tabBtnLabel:getScaleX()*0.8)
            tabBtnLabel:setScaleY(tabBtnLabel:getScaleY()*0.8)
        end
        if index==self.selectedTabIndex then
            tabBtnItem:setEnabled(false)
        end
        index=index+1
    end
    self.panelLineBg:setAnchorPoint(ccp(0.5,1))
    local diff = 305
    if G_VisibleSizeHeight>960 then
        diff = 475
    end
    self.panelLineBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-40,G_VisibleSizeHeight-diff))
    self.panelLineBg:setPosition(ccp(G_VisibleSizeWidth/2,posY-23))
end

function superEquipAdvanceDialog:doUserHandler()
    self:initLayer(1)
    self:initLayer(2)
    self:initLayer(3)
    self:initLayer(4)
    self:tabClick(self.selectedTabIndex)
end

function superEquipAdvanceDialog:initLayer(color)
    superEquipVoApi:clearTempEquip(color)
    self["layer"..color] = CCLayer:create()
    self.bgLayer:addChild(self["layer"..color],2)
    local equipPos = {  -- 装备框位置
        {x=125,y=G_VisibleSizeHeight-355}, -- 1
        {x=G_VisibleSizeWidth/2,y=G_VisibleSizeHeight-258}, -- 2
        {x=515,y=G_VisibleSizeHeight-355}, -- 3
        {x=515,y=G_VisibleSizeHeight-575}, -- 4
        {x=G_VisibleSizeWidth/2,y=G_VisibleSizeHeight-670}, -- 5
        {x=125,y=G_VisibleSizeHeight-575}, -- 6
        {x=G_VisibleSizeWidth/2,y=G_VisibleSizeHeight-465}, -- 7
    }
    -- 添加 选择装备的layer
    self:addSelectSuperEquipLayer(self["layer"..color],color,equipPos)

    local function showInfo()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local tabStr={"\n",getlocal("superEquip_advance_info_4"),"\n",getlocal("superEquip_advance_info_3"),"\n",getlocal("superEquip_advance_info_2"),"\n",getlocal("superEquip_advance_info_1"),"\n"}
        local tabColor={nil,nil,nil,nil,nil,nil,nil,nil,nil}
        local td=smallDialog:new()
        local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,G_t5,tabColor)
        sceneGame:addChild(dialog,self.layerNum+1) 
    end
    local infoItem = GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",showInfo,11,nil,nil)
    local infoBtn = CCMenu:createWithItem(infoItem)
    infoBtn:setPosition(ccp(G_VisibleSizeWidth-85,G_VisibleSizeHeight-195))
    infoBtn:setTouchPriority(-(self.layerNum-1)*20-4)
    self["layer"..color]:addChild(infoBtn,1)
end

-- 添加超级装备icon
-- id：装备id
-- color：装备品阶星级
-- name：是否指定名字 ？？？？？？
function superEquipAdvanceDialog:addTouchSuperEquipSp(parent,id,color)
    -- 点击移除掉装备
    local function touchSpRemove()
        if id~=nil then 
            PlayEffect(audioCfg.mouseClick)
            -- 从已选择列表里面删除
            superEquipVoApi:deleteTempEquip(color,id)
            -- 移除装备sp
            local sp = parent:getChildByTag(10900)
            sp:removeFromParentAndCleanup(true)
            sp = nil
            -- 显示小加号
            local addSp = tolua.cast(parent:getChildByTag(10),"CCSprite")
            addSp:setVisible(true)
        end
    end
    if id~=nil then
        local spBg = superEquipVoApi:getEquipIcon(id,touchSpRemove,nil,nil,nil,color,"superEquip_advance_cell.png")
        spBg:setTag(10900)
        spBg:setIsSallow(true)
        spBg:setPosition(getCenterPoint(parent))
        spBg:setTouchPriority((-(self.layerNum-1)*20-2))
        parent:addChild(spBg)

        local iconSp = tolua.cast(spBg:getChildByTag(10901),"CCSprite")
        if iconSp and id==nil then
            iconSp:setPosition(ccp(iconSp:getPositionX()-2,iconSp:getPositionX()+7))
        end

        local starSp
        local px
        local py
        if color==nil then
            color = superEquipVoApi:getEquipCfgById(id).color
        end
        for k=1,color do 
            starSp = tolua.cast(spBg:getChildByTag(10990+k),"CCSprite")
            px = spBg:getContentSize().width - starSp:getContentSize().width/2*k
            py = spBg:getContentSize().height - starSp:getContentSize().height/2
            starSp:setPosition(ccp(px,py))
        end

        local nameLb = tolua.cast(spBg:getChildByTag(10904),"CCLabelTTF")
        if id then
        else
            nameLb:setVisible(false)
        end

        local typeIcon = tolua.cast(spBg:getChildByTag(5),"CCLabelTTF")
        if typeIcon then
            typeIcon:setVisible(false)
        end
    else
        local spBg = CCSprite:createWithSpriteFrameName("superEquip_advance_cell.png")
        spBg:setPosition(getCenterPoint(parent))
        parent:addChild(spBg)

        local iconSp = CCSprite:createWithSpriteFrameName("superEquip_advance_unknow.png")
        iconSp:setAnchorPoint(ccp(0.5,0.5))
        iconSp:setPosition(ccp(spBg:getContentSize().width/2,spBg:getContentSize().height/2-6))
        spBg:addChild(iconSp)

        local starSp
        local px
        local py
        for k=1,color do 
            starSp = CCSprite:createWithSpriteFrameName("StarIcon.png")
            starSp:setScale(20/starSp:getContentSize().width)
            px = spBg:getContentSize().width - starSp:getContentSize().width/2*k
            py = spBg:getContentSize().height - starSp:getContentSize().height/2
            starSp:setPosition(ccp(px,py))
            spBg:addChild(starSp,1)
        end
    end
end

-- 添加选择超级装备的layer
function superEquipAdvanceDialog:addSelectSuperEquipLayer(layer,color,equipPos)
    
    local borderBg = LuaCCScale9Sprite:createWithSpriteFrameName("superEquip_advance_bg.png",CCRect(5,5,1,1),function ()end)
    borderBg:setContentSize(CCSizeMake(self.panelLineBg:getContentSize().width-6,self.panelLineBg:getContentSize().height-6))
    borderBg:setAnchorPoint(ccp(0.5,1))
    borderBg:setPosition(ccp(G_VisibleSizeWidth/2,self.panelLineBg:getPositionY()-3))
    layer:addChild(borderBg)

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local borderSp = CCSprite:create("public/superEquip/superEquip_advance_center.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    borderSp:setScale(548/borderSp:getContentSize().width)
    borderSp:setPosition(ccp(G_VisibleSizeWidth/2,equipPos[7].y))
    layer:addChild(borderSp)

    -- 几个装备合成一个
    equipNum = superEquipCfg.equipAdvance.equipnum
    -- 摆放六边形，第七个放中间
    local function selectEquipFunc(object,name,tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        if tag<=equipNum then
            local function callBack(id)
                local equipBg -- 空位置的背景精灵
                local bgTag -- 计算背景精灵的tag
                local idNum = SizeOfTable(id) -- 需要加入的id数量
                local okNum = 0 -- 已经添加完的数量
                for k=tag,tag+5 do
                    -- 如果tag超过6，回到首位1，循环一圈，查找空位置
                    bgTag = k>6 and (k-6) or k
                    equipBg = layer:getChildByTag(bgTag)
                    if equipBg:getChildByTag(10900)==nil then
                        -- 添加到已选择列表
                        superEquipVoApi:addTempEquip(color,id[okNum+1])
                        -- 添加此次选择的超级装备到空位置
                        self:addTouchSuperEquipSp(equipBg,id[okNum+1],nil,self.layerNum)
                        -- 隐藏小加号
                        local addSp = tolua.cast(equipBg:getChildByTag(10),"CCSprite")
                        addSp:setVisible(false)
                        okNum = okNum + 1
                    end
                    if okNum>=idNum then
                        do break end
                    end
                end
            end
            require "luascript/script/game/scene/gamedialog/superEquipDialog/selectEquipDialog"
            selectEquipDialog:showSelectEquipDialog(color,self.layerNum+1,callBack)
            PlayEffect(audioCfg.mouseClick)
        end
    end
    -- 装备需要摆放的位置坐标
    local bgPos
    for k,v in pairs(equipPos) do
        bgPos = ccp(v.x,v.y)
        local bgName = "superEquip_advance_space.png"
        -- 第七个空位置的层级最低
        local zOrder = 2 
        if k==7 then
            zOrder = 1
            bgName = "superEquip_advance_cell.png"
        end
        -- 装备空位置
        local equipBg = LuaCCSprite:createWithSpriteFrameName(bgName,selectEquipFunc)
        equipBg:setPosition(bgPos)
        equipBg:setTag(k)
        equipBg:setTouchPriority((-(self.layerNum-1)*20-1))
        layer:addChild(equipBg,zOrder)
        -- 前六个位置是选择消耗装备的，第七个位置显示合成的未知装备
        if k<=equipNum then
            -- 加号
            local addSp = CCSprite:createWithSpriteFrameName("superEquip_advance_add.png")
            addSp:setPosition(ccp(equipBg:getContentSize().width/2-1,equipBg:getContentSize().height/2+5))
            -- addSp:setScale(1.3)
            addSp:setTag(10)
            equipBg:addChild(addSp)
            -- 忽隐忽现
            local fade1 = CCFadeTo:create(1,55)
            local fade2 = CCFadeTo:create(1,255)
            local seq = CCSequence:createWithTwoActions(fade1,fade2)
            local repeatEver = CCRepeatForever:create(seq)
            addSp:runAction(repeatEver)
        else
            self:addTouchSuperEquipSp(equipBg,nil,color+1)
        end
    end

    -- 坐标y
    local btnPosY = G_VisibleSizeHeight-810
    local function autoHander()
        self:autoAddHander(layer,color,true)
    end
    -- 自动放入
    local itemAuto= GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",autoHander,101,getlocal("superEquip_btn_auto_input"),25)
    itemAuto:setPosition(ccp(110,btnPosY+70))
    itemAuto:setScale(0.85)

    local function oneKeyHandler()
        -- 进阶消耗的装备列表
        local elist = superEquipVoApi:getOneKeyEquip(color)
        -- 消耗的装备数量
        local useEquipNum = SizeOfTable(elist)
        -- 需要消耗进阶道具的数量
        local needPropNum = math.floor(useEquipNum/6)
        if useEquipNum<1 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("superEquip_advance_not_enough"),30)
            do return end
        end
        -- 进阶所需道具
        local advanceNeedProp = self:getAdvanceProp(color)
        local propId = (tonumber(advanceNeedProp.key) or tonumber(RemoveFirstChar(advanceNeedProp.key)))
        local propNum = bagVoApi:getItemNumId(propId)
        local advancePropCost =  propCfg[advanceNeedProp.key].gemCost
        -- 使用钻石数量
        local advanceGem = 0
        -- 使用道具的数量
        local usePropNum = 0
        if propNum<needPropNum then
            advanceGem = advancePropCost*(needPropNum-propNum)
            usePropNum = propNum
        else
            usePropNum = needPropNum
        end
        -- 一键进阶
        local function oneKeyConfirm()
            -- 进阶回调
            local function advanceBack(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    if advanceGem>0 then
                        --扣除钻石
                        playerVoApi:setGems(playerVoApi:getGems()-advanceGem)
                    end
                    if usePropNum>0 then
                        bagVoApi:useItemNumId(propId,usePropNum)
                    end
                    -- 刷新道具数量
                    self:refreshPropNum(layer,color)
                    -- 格式化装备奖励
                    local award = FormatItem(sData.data.reward)
                    if award and SizeOfTable(award)<5 then
                        for k,v in pairs(award) do
                            award[k].equipColor = color+1
                        end
                        G_showRewardTip(award,true)
                    else
                        -- 获得装备内容重新封装
                        local content={}
                        local msgContent={}
                        -- 装备颜色
                        local nameColor = {G_ColorEquipGreen,G_ColorEquipBlue,G_ColorEquipPurple,G_ColorEquipOrange}
                        nameColor = nameColor[color]
                        -- 封装
                        for k,v in pairs(award) do
                            local showStr=getlocal("congratulationsGet",{v.name .. " x" .. v.num})
                            table.insert(msgContent,showStr)
                            table.insert(content,{award=v,point=0,index=k,color=nameColor})
                        end
                        -- 显示获得
                        if content and SizeOfTable(content)>0 then
                            local function confirmHandler(awardIdx)
                            end
                            smallDialog:showSearchEquipDialog("TankInforPanel.png",CCSizeMake(550,650),CCRect(0, 0, 400, 350),CCRect(130, 50, 1, 1),getlocal("superEquip_advance_get"),content,nil,true,self.layerNum+1,confirmHandler,true,true,nil,nil,nil,msgContent)
                        end
                    end
                    -- 清理已选择的装备
                    superEquipVoApi:clearTempEquip(color)
                    -- 刷新装备列表
                    superEquipVoApi:refreshEquipListByColor({color,(color+1)})
                    -- 清掉所有装备图标
                    for k=1,6 do
                        -- 空位置背景精灵
                        local nullSp = layer:getChildByTag(k)
                        -- 移除装备iconBg
                        local iconBg = nullSp:getChildByTag(10900)
                        if iconBg then
                            iconBg:removeFromParentAndCleanup(true)
                            iconBg = nil
                        end
                        -- 显示小加号
                        local addSp = tolua.cast(nullSp:getChildByTag(10),"CCSprite")
                        if addSp then
                            addSp:setVisible(true)
                        end
                    end
                end
            end
            -- 格式化进阶消耗的装备列表
            elist = superEquipVoApi:formatEquipList(elist)
            -- 进阶
            local function oneKeySocket(useGems)
                local function socketHandler()
                    socketHelper:superEquipAdvance(elist,useGems,advanceBack)
                end
                -- 判断是否为消耗紫色装备进阶橙色装备
                if color==4 then
                    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),socketHandler,getlocal("dialog_title_prompt"),getlocal("superEquip_advance_high_prompt",{needPropNum*6,needPropNum}),nil,self.layerNum+1)
                else
                    socketHandler()
                end
            end
            -- 道具数量不足，使用钻石补充
            if advanceGem>0 then
                local function onConfirm()
                    -- 判断钻石是否足够
                    local needGem = advanceGem - playerVoApi:getGems()
                    if needGem>0 then
                        GemsNotEnoughDialog(nil,nil,needGem,self.layerNum+1,advanceGem)
                    else
                        oneKeySocket(true)
                    end
                end
                smallDialog:showSureAndCancle("aD_smallBg.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(134,100,2,1),onConfirm,getlocal("dialog_title_prompt"),getlocal("superEquip_advance_no_prop",{advanceGem}),nil,self.layerNum+1)
            else
                oneKeySocket()
            end
        end
        -- 提示消耗
        smallDialog:showSureAndCancle("aD_smallBg.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(134,100,2,1),oneKeyConfirm,getlocal("dialog_title_prompt"),getlocal("superEquip_one_key_promp",{needPropNum,getlocal("superEquip_tab_title_"..(color+1)),needPropNum,getlocal("sample_prop_name_"..propId)}),nil,self.layerNum+1)
    end
    -- 一键进阶
    local itemOneKey = GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",oneKeyHandler,102,getlocal("superEquip_btn_one_key"),25)
    itemOneKey:setPosition(ccp(530,btnPosY+70))
    itemOneKey:setScale(0.85)

    local function advanceHandler()
        -- 判断所选装备
        if superEquipVoApi:getSelectNum(color)~=6 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("superEquip_advance_null_prompt"),30)
            do return end
        end
        -- 获取所选道具
        local elist = superEquipVoApi:getTempList(color)
        -- 格式化
        elist = superEquipVoApi:formatEquipList(elist)
        -- 进阶所需道具
        local advanceNeedProp = self:getAdvanceProp(color)
        local propId = (tonumber(advanceNeedProp.key) or tonumber(RemoveFirstChar(advanceNeedProp.key)))
        local propNum = bagVoApi:getItemNumId(propId)
        -- 道具多少钱一个
        local advancePropCost = propCfg[advanceNeedProp.key].gemCost
        -- 使用钻石进阶
        local advanceGem = advancePropCost
        -- 是否使用钻石进阶
        local isUseGems = false
        -- 进阶回调
        local function advanceBack(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                local award = FormatItem(sData.data.reward)
                superEquipVoApi:clearTempEquip(color)
                -- 刷新装备列表
                superEquipVoApi:refreshEquipListByColor({color,(color+1)})
                -- 显示粒子动画
                self:showGetReward(award,self.layerNum+1,color+1)
                if isUseGems==true then
                    -- 扣除钻石
                    playerVoApi:setGems(playerVoApi:getGems()-advanceGem)
                else
                    bagVoApi:useItemNumId(propId,1)
                end
                -- 刷新道具数量
                self:refreshPropNum(layer,color)
                -- 动画处理
                for k=1,6 do
                    -- 空位置背景精灵
                    local nullSp = layer:getChildByTag(k)
                    -- 找到装备的iconBg,准备移除
                    local iconBg = tolua.cast(nullSp:getChildByTag(10900),"CCSprite")
                    iconBg:setOpacity(0)
                    -- 找到装备名称
                    local nameLb = iconBg:getChildByTag(10904)
                    nameLb:removeFromParentAndCleanup(true)
                    
                    local starSp
                    for i=1,5 do
                        -- 找到装备的星星
                        starSp = iconBg:getChildByTag(10990+i)
                        if starSp then
                            starSp:removeFromParentAndCleanup(true)
                        end
                    end
                    
                    local function removeIcon()
                        iconBg:removeFromParentAndCleanup(true)
                        iconBg = nil
                        -- 显示小加号
                        local addSp = tolua.cast(nullSp:getChildByTag(10),"CCSprite")
                        addSp:setVisible(true)
                    end
                    local tagetPos = ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-465)
                    local sourcePos = ccp(nullSp:getPositionX(),nullSp:getPositionY())
                    local delayTime = CCDelayTime:create(0.5)
                    local moveTo = CCMoveBy:create(0.8,ccp(tagetPos.x-sourcePos.x,tagetPos.y-sourcePos.y))
                    local removeCallBack = CCCallFunc:create(removeIcon)
                    acArr = CCArray:create()
                    acArr:addObject(delayTime)
                    acArr:addObject(moveTo)
                    acArr:addObject(removeCallBack)
                    local seq = CCSequence:create(acArr)
                    iconBg:runAction(seq)
                end
            end
        end
        -- 进阶
        local function oneKeySocket(useGems)
            local function socketHandler()
                socketHelper:superEquipAdvance(elist,useGems,advanceBack)
            end
            -- 判断是否为消耗紫色装备进阶橙色装备
            if color==4 then
                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),socketHandler,getlocal("dialog_title_prompt"),getlocal("superEquip_advance_high_prompt",{6,1}),nil,self.layerNum+1)
            else
                socketHandler()
            end
        end
        -- 道具数量不足
        if propNum<1 then
            local function onConfirm()
                isUseGems = true
                -- 判断钻石是否足够
                local needGem = advanceGem - playerVoApi:getGems()
                if needGem>0 then
                    GemsNotEnoughDialog(nil,nil,needGem,self.layerNum+1,advanceGem)
                else
                    oneKeySocket(true)
                end
            end
            smallDialog:showSureAndCancle("aD_smallBg.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(134,100,2,1),onConfirm,getlocal("dialog_title_prompt"),getlocal("superEquip_advance_no_prop",{advanceGem}),nil,self.layerNum+1)
        else
            oneKeySocket()
        end
    end
    -- 进阶
    local itemAdvance = GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",advanceHandler,103,getlocal("superEquip_btn_one_advance"),25)
    itemAdvance:setPosition(ccp(530,btnPosY-100))
    itemAdvance:setScale(0.85)

    local menu = CCMenu:create()
    menu:addChild(itemAuto)
    menu:addChild(itemOneKey)
    menu:addChild(itemAdvance)
    menu:setPosition(ccp(0,0))
    menu:setTouchPriority((-(self.layerNum-1)*20-1))
    layer:addChild(menu)

    -- 进阶所需道具
    local advanceNeedProp = self:getAdvanceProp(color)
    local advanceBookSp = G_getItemIcon(advanceNeedProp,50,true,self.layerNum,nil,nil,nil,nil,nil,false,0)
    advanceBookSp:setPosition(ccp(507,btnPosY-30))
    advanceBookSp:setTouchPriority((-(self.layerNum-1)*20-1))
    layer:addChild(advanceBookSp)
    -- 数量
    local advanceNumLb = GetTTFLabel("",G_t11)
    advanceNumLb:setAnchorPoint(ccp(0,0.5))
    advanceNumLb:setPosition(ccp(advanceBookSp:getPositionX()+advanceBookSp:getContentSize().width*0.5/2+8,advanceBookSp:getPositionY()))
    advanceNumLb:setTag(234)
    layer:addChild(advanceNumLb)
    self:refreshPropNum(layer,color)

    local fontSize = 25
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
        fontSize = 22
    end
    -- 进阶提示  
    local advancePromptLb = GetTTFLabelWrap(getlocal("superEquip_advance_prompt",{getlocal("superEquip_tab_title_"..(color+1))}),G_t11,CCSizeMake(420,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    advancePromptLb:setAnchorPoint(ccp(0,1))
    advancePromptLb:setPosition(ccp(25,btnPosY-15))
    layer:addChild(advancePromptLb)
    -- 变色
    if color==2 then
        advancePromptLb:setColor(G_ColorEquipGreen)
    elseif color==3 then
        advancePromptLb:setColor(G_ColorEquipBlue)
    elseif color==4 then
        advancePromptLb:setColor(G_ColorEquipPurple)
    end
end

-- 刷新进阶道具的数量
function superEquipAdvanceDialog:refreshPropNum(layer,color)
    local numLb = tolua.cast(layer:getChildByTag(234),"CCLabelTTF")
    if numLb then
        local advanceNeedProp = self:getAdvanceProp(color)
        local propId = (tonumber(advanceNeedProp.key) or tonumber(RemoveFirstChar(advanceNeedProp.key)))
        -- 道具有多少
        local propNum = bagVoApi:getItemNumId(propId)
        numLb:setString(propNum.."/"..advanceNeedProp.num)
        if propNum<advanceNeedProp.num then
            numLb:setColor(G_notOwnedColor)
        else
            numLb:setColor(G_ownedColor)
        end
    end
end

function superEquipAdvanceDialog:showGetReward(item,layerNum,color)
    local layer = CCLayer:create()
    sceneGame:addChild(layer,layerNum)
    local function callback()
    end
    local sceneSp=LuaCCScale9Sprite:createWithSpriteFrameName("black_bg_image.png",CCRect(5, 5, 1, 1),function ()end)
    sceneSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    sceneSp:setOpacity(0)
    sceneSp:setAnchorPoint(ccp(0,0))
    sceneSp:setPosition(ccp(0,0))
    sceneSp:setTouchPriority(-(layerNum-1)*20-1)
    layer:addChild(sceneSp)
    local function callback1()
        local particleS = CCParticleSystemQuad:create("public/superEquip/advance/superEquipAdvance1.plist")
        particleS:setPositionType(kCCPositionTypeFree)
        particleS:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-445))
        layer:addChild(particleS,10)
        local particleS = CCParticleSystemQuad:create("public/superEquip/advance/superEquipAdvance2.plist")
        particleS:setPositionType(kCCPositionTypeFree)
        particleS:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-445))
        layer:addChild(particleS,11)
    end

    local function callback4()
        local particleS = CCParticleSystemQuad:create("public/superEquip/advance/superEquipAdvance3.plist")
        particleS:setScale(2.5)
        particleS:setPositionType(kCCPositionTypeFree)
        particleS:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-445))
        layer:addChild(particleS,13)
    end

    local function callback2()
        local colorTb = { "white","green","blue","purple","yellow" }
        local particleS = CCParticleSystemQuad:create("public/superEquip/superEquipGet"..colorTb[color]..".plist")
        particleS:setPositionType(kCCPositionTypeFree)
        particleS:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-445))
        layer:addChild(particleS,12)
    end
    -- 抽奖的亮晶晶特效
    local function showLotteryStarParticle(parent)
        if parent then
            -- 按钮点击加粒子特效
            local starParticleS = CCParticleSystemQuad:create("public/btnParticle/lotteryStarParticle.plist")
            starParticleS:setPosition(getCenterPoint(parent))
            starParticleS:setScale(1.5)
            parent:addChild(starParticleS,5)
        end
    end
    local callFunc1=CCCallFunc:create(callback1)
    local callFunc2=CCCallFunc:create(callback2)
    local delay=CCDelayTime:create(0.2)
    local delay2=CCDelayTime:create(0.5)
    local acArr=CCArray:create()
    local function callback3()
        local titleBg = CCSprite:createWithSpriteFrameName("attribute_title.png")
        titleBg:setPosition(layer:getContentSize().width/2,layer:getContentSize().height - 120)
        layer:addChild(titleBg)
        
        local promptStr = getlocal("superEquip_advance_success")
        local equipVo = superEquipVoApi:getEquipVoByIdAndColor(item[1].key)
        if equipVo.num==1 then
            promptStr = getlocal("superEquip_getNewEquipDesc")
        end
        local fontSize = 32
        if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
            fontSize = 25
        end
        local lb=GetTTFLabel(promptStr,G_t5)
        lb:setPosition(getCenterPoint(titleBg))
        titleBg:addChild(lb)
        local function callback31()
            local function ok( ... )
                layer:removeAllChildrenWithCleanup(true)                   
                layer:removeFromParentAndCleanup(true)
            end
            local okItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",ok,nil,getlocal("confirm"),25)
            local okBtn=CCMenu:createWithItem(okItem)
            okBtn:setTouchPriority(-(layerNum-1)*20-5)
            okBtn:setAnchorPoint(ccp(0.5,0.5))
            okBtn:setPosition(ccp(G_VisibleSizeWidth/2,150))
            layer:addChild(okBtn,11)
        end

        local posCfg = {{G_VisibleSizeWidth/2,G_VisibleSizeHeight-445}}
        item = item[1]
        if item~=nil then
            local function showItemInfo(tag)
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                require "luascript/script/game/scene/gamedialog/superEquipDialog/superEquipInfoDialog"
                local smallDialog=superEquipInfoDialog:new()
                smallDialog:init(layerNum+1,item.key,4)
            end
            local mIcon = superEquipVoApi:getEquipIconNoBg(item.key,28,nil,showItemInfo)
            if mIcon then
                mIcon:setTouchPriority(-(layerNum-1)*20-5)
                mIcon:setScale(0)
                mIcon:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-445))
                layer:addChild(mIcon,15)
                -- 名称
                local nameLb = tolua.cast(mIcon:getChildByTag(1),"CCLabelTTF")
                if nameLb then
                    nameLb:setPosition(ccp(nameLb:getPositionX(), nameLb:getPositionY()-35))
                end
                -- 星星
                local starSp 
                for k=1,5 do
                    starSp = tolua.cast(mIcon:getChildByTag(10+k),"CCLabelTTF")
                    if starSp then
                        starSp:setPosition(ccp(starSp:getPositionX(),starSp:getPositionY()-25))
                    end
                end
                -- 动画
                local callback4=CCCallFunc:create(callback4)
                local ccScaleTo = CCScaleTo:create(0.3,1)
                local callFunc3=CCCallFuncN:create(callback31)
                local function addParticle(icon)
                    local tag = icon:getTag()
                    showLotteryStarParticle(icon)
                end
                local callFunParticle = CCCallFuncN:create(addParticle)
                local delayTime = CCDelayTime:create(0.5)
                local iconAcArr=CCArray:create()
                iconAcArr:addObject(callback4)
                iconAcArr:addObject(delayTime)
                iconAcArr:addObject(ccScaleTo)
                iconAcArr:addObject(callFunParticle)
                iconAcArr:addObject(callFunc3)
                local seq=CCSequence:create(iconAcArr)
                mIcon:runAction(seq)
            end
        end
    end
    
    local callFunc3=CCCallFunc:create(callback3)
    local delay = CCDelayTime:create(0.7)
    local opacityAc = CCFadeTo:create(0.7,150)
    acArr:addObject(callFunc1)
    acArr:addObject(delay2)
    acArr:addObject(opacityAc)
    acArr:addObject(callFunc2)
    acArr:addObject(callFunc3)
    local seq=CCSequence:create(acArr)
    sceneSp:runAction(seq)
end

-- 获取进阶所需的道具
function superEquipAdvanceDialog:getAdvanceProp(color)
    -- 进阶所需道具，读配置
    local advanceNeedProp = superEquipCfg.equipAdvance.prop[color]
    advanceNeedProp = FormatItem(advanceNeedProp)
    advanceNeedProp = advanceNeedProp[1]
    return advanceNeedProp
end

function superEquipAdvanceDialog:tabClick(idx)
    PlayEffect(audioCfg.mouseClick)
    for k,v in pairs(self.allTabs) do
         if v:getTag()==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx
         else
            v:setEnabled(true)
         end
    end
    self:switchTab(self.selectedTabIndex+1)
end

function superEquipAdvanceDialog:tabClickColor(idx)

end

function superEquipAdvanceDialog:switchTab(index)
    if index==nil then
        index=1
    end
    for i=1,4 do
        if(i==index)then
            if(self["layer"..i]~=nil)then
                self["layer"..i]:setPosition(ccp(0,0))
                self["layer"..i]:setVisible(true)
                self:autoAddHander(self["layer"..i],i)
            end
        else
            if(self["layer"..i]~=nil)then
                self["layer"..i]:setPosition(ccp(999333,0))
                self["layer"..i]:setVisible(false)
            end
        end
    end
end

function superEquipAdvanceDialog:autoAddHander(layer,color,isClick)
    -- 获取6件装备
    local equipTb = superEquipVoApi:autoSelectEquip(color)
    -- 从6个位置中找一个空位置，填入
    local function addEquipFunc(id)
        local equipBg -- 空位置的背景精灵
        local bgTag -- 背景精灵的tag
        for i=1,6 do
            equipBg = layer:getChildByTag(i)
            if equipBg:getChildByTag(10900)==nil then
                -- 添加到已选择列表
                superEquipVoApi:addTempEquip(color,id)
                -- 添加此次选择的超级装备到空位置
                self:addTouchSuperEquipSp(equipBg,id,nil)
                -- 隐藏小加号
                local addSp = tolua.cast(equipBg:getChildByTag(10),"CCSprite")
                addSp:setVisible(false)
                do return end
            end
        end
    end
    -- 自动选择的装备数量
    local autoNum = SizeOfTable(equipTb)
    -- 当前已经填充的装备
    local haveList = superEquipVoApi:getTempList(color)
    -- 小于6件提示不足，必须是玩家点击的情况才提示
    if isClick and (autoNum+SizeOfTable(haveList))<6 then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("superEquip_advance_not_enough"),30)
    end
    -- 添加装备图标
    for k,v in pairs(equipTb) do
        addEquipFunc(v)
    end
end

function superEquipAdvanceDialog:dispose()
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/superEquip/superEquip_advance_center.jpg")
end
