armorMatrixRecruitDialog=commonDialog:new()

function armorMatrixRecruitDialog:new(selectedIndex)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    nc.state = 0 
    nc.currentTag=nil
    nc.commonFree=false
    nc.advanceFree=false
    nc.leftPurpleLb = nil
    self.checkIndex= selectedIndex~= nil and selectedIndex or 1 -- 默认选中普通
    -- G_ap("public/armorMatrix/armorMatrixImage")
    return nc
end

function armorMatrixRecruitDialog:doUserHandler()
	self.panelLineBg:setVisible(false)
    local function touchDialog()
        if self.state == 2 then
            PlayEffect(audioCfg.mouseClick)
            self.state=3 
        end
    end
    self.touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchDialog);
    self.touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-10)
    local rect=CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight)
    self.touchDialogBg:setContentSize(rect)
    self.touchDialogBg:setOpacity(0)
    self.touchDialogBg:setIsSallow(false) -- 点击事件透下去
    self.touchDialogBg:setPosition(getCenterPoint(self.bgLayer))
    self.bgLayer:addChild(self.touchDialogBg,1)

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local bigBg=CCSprite:create("public/armorMatrix/armorMatrix_bkg3.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    bigBg:setAnchorPoint(ccp(0.5,1))
    bigBg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-80))
    self.bgLayer:addChild(bigBg)

    -- local function onLoadIcon(fn,icon)
    --     if self and self.bgLayer and icon then
    --         self.bgLayer:addChild(icon)
    --         icon:setScaleX(self.bgLayer:getContentSize().width/icon:getContentSize().width)
    --         icon:setScaleY((self.bgLayer:getContentSize().height-80)/icon:getContentSize().height)
    --         icon:setPosition(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height/2-40)
    --         icon:setColor(G_ColorGray)
    --     end
    -- end
    -- local url="http://" .. base.serverUserIp .."/tankheroclient/tankimg/function/armorBg.jpg"
    -- local webImage = LuaCCWebImage:createWithURL(url,onLoadIcon)

    -- 显示至少还需要几次高级抽奖则必中紫色装备
    self.leftPurpleLb = GetTTFLabelWrap(getlocal("armorMatrix_recruit_left_count",{armorMatrixVoApi:getLeftCountForPurple()}),G_t5,CCSizeMake(G_VisibleSizeWidth-200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter,"Helvetica-bold")
    self.leftPurpleLb:setAnchorPoint(ccp(0.5,0.5))
    self.leftPurpleLb:setPosition(ccp(G_VisibleSizeWidth/2,250))
    self.bgLayer:addChild(self.leftPurpleLb)

	local startH=G_VisibleSizeHeight-100

    -- self.checkIndex=1 -- 默认选中普通

	self:initHeader()


    self:initBottom()

    -- 引导下一步
    if(otherGuideMgr.isGuiding and otherGuideMgr.curStep and otherGuideMgr.curStep==29)then
        otherGuideMgr:toNextStep(30)
    end

    local sx=G_SW-50
    local sy=380
    self.rateBtn = G_addRateBtn(self.bgLayer,"hjby",self.layerNum, sx,sy)
    sy=sy-90

    G_addHistoryBtn(4,self.bgLayer,self.layerNum,sx,sy)
    sy=sy-120

    local function goBag()
        self:disposeRewardLayer()
        self:close()
        armorMatrixVoApi:showBagDialog(self.layerNum)
    end
    G_addBtn(self.bgLayer, self.layerNum, ccp(sx,sy), "", "armorMatrix_btn3.png", "armorMatrix_btn3.png", goBag, {anchorCcp=ccp(0.5,0)})
    G_addLb(self.bgLayer, ccp(sx, sy-2), getlocal("armorMatrix_bag_title"), G_getLS(20,16), {anchorCcp=ccp(0.5,1)})
end

function armorMatrixRecruitDialog:initTableView()
end

function armorMatrixRecruitDialog:initHeader()
    local posY=G_VisibleSizeHeight-80

    local topBg=CCSprite:createWithSpriteFrameName("armor_arm_bg.png")
    topBg:setAnchorPoint(ccp(0.5,1))
    topBg:setPosition(G_VisibleSizeWidth/2,posY)
    self.bgLayer:addChild(topBg)

    local posTb={ccp(65,posY),ccp(G_VisibleSizeWidth-65,posY)}
    self.downSpTb={}

    for k,v in pairs(posTb) do
        local upSp=CCSprite:createWithSpriteFrameName("armor_arm_up.png")
        self.bgLayer:addChild(upSp,2)
        upSp:setAnchorPoint(CCPointMake(0.5,1))
        upSp:setPosition(v)
        local upSize=upSp:getContentSize()

        
        local downSp=CCSprite:createWithSpriteFrameName("armor_arm_down.png")
        upSp:addChild(downSp)
        local downSize=downSp:getContentSize()
        if k==1 then
            downSp:setAnchorPoint(CCPointMake((downSize.width-11)/downSize.width,(downSize.height-123)/downSize.height))
            downSp:setPosition(upSize.width/2-5,125)
        else
            downSp:setAnchorPoint(CCPointMake(11/downSize.width,(downSize.height-123)/downSize.height))
            downSp:setPosition(upSize.width/2+5,125)
        end
        downSp:setFlipY(true)
        if k==2 then
            upSp:setFlipX(true)
        else
            downSp:setFlipX(true)
        end
        self.downSpTb[k]=downSp
    end

    -- 选择
    local iconPicTb={"armor_recruit_blue.png","armor_recruit_purple.png"}
    local titleTb={getlocal("normal"),getlocal("daily_lotto_tip_6")}
    self.grayTb1={}
    self.grayTb2={}

    self.checkSpTb={}
    self.timteLbTb={}
    local checkPosY=G_VisibleSizeHeight-480
    for i=1,2 do
        local function checkfunc(hd,fn,idx)
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
                PlayEffect(audioCfg.mouseClick)
            end

            if self.checkIndex==idx then
                return --  点击本身选中的返回
            end
            self.checkIndex=idx
            self:switchNode()
        end
        local checkSp=LuaCCSprite:createWithSpriteFrameName(iconPicTb[i],checkfunc)
        self.bgLayer:addChild(checkSp,4)
        checkSp:setTouchPriority(-(self.layerNum-1)*20-4)
        checkSp:setScale(0.8)
        checkSp:setTag(i)
        self.checkSpTb[i]=checkSp
        table.insert(self["grayTb" .. i],checkSp)
        
        local checkSpSize=checkSp:getContentSize()
        if i==1 then
            checkSp:setPosition(G_VisibleSizeWidth/2-checkSpSize.width/2,checkPosY)
        else
            checkSp:setPosition(G_VisibleSizeWidth/2+checkSpSize.width/2,checkPosY)
        end

        if armorCfg and armorCfg.recruitGetColor then
            local recruitColorCfg = armorCfg.recruitGetColor[i]
            local rewardPosTb = G_getIconSequencePosx(2,60,checkSpSize.width/2,SizeOfTable(recruitColorCfg))
            for k,v in pairs(recruitColorCfg) do
                local rewardPic 
                if(v==1)then
                    rewardPic="amIconBgGray.png"
                elseif(v==2)then
                    rewardPic="amIconBgGreen.png"
                elseif(v==3)then
                    rewardPic="amIconBgBlue.png"
                elseif(v==4)then
                    rewardPic="amIconBgPurple.png"
                elseif(v==5)then
                    rewardPic="amIconBgOrange.png"
                end

                local rewardSp=CCSprite:createWithSpriteFrameName(rewardPic)
                rewardSp:setScale(0.5)
                rewardSp:setAnchorPoint(ccp(0.5,0.5))
                rewardSp:setPosition(ccp(rewardPosTb[k],90))
                checkSp:addChild(rewardSp)
                table.insert(self["grayTb" .. i],rewardSp)

                local rewardMaskSp = CCSprite:createWithSpriteFrameName("armor_qMark.png")
                rewardMaskSp:setPosition(getCenterPoint(rewardSp))
                rewardSp:addChild(rewardMaskSp)
            end
        end

        
        local titleLb=GetTTFLabelWrap(titleTb[i],25,CCSizeMake(220,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter,"Helvetica-bold")
        titleLb:setAnchorPoint(ccp(0.5,0.5))
        titleLb:setPosition(checkSpSize.width/2,checkSpSize.height-25)
        checkSp:addChild(titleLb)
        table.insert(self["grayTb" .. i],titleLb)

        local timeLb=GetTTFLabelWrap("",25,CCSizeMake(200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter,"Helvetica-bold")
        checkSp:addChild(timeLb)
        timeLb:setPosition(checkSp:getContentSize().width/2,40)
        self.timteLbTb[i]=timeLb
        table.insert(self["grayTb" .. i],timeLb)
    end
    self:setGrayTbColor()

    self:resert() -- 机械臂的初始角度，选择框的初始位置

    --提示是否自动分解的文本和checkbox
    local sAutoKey = armorMatrixVoApi:getServerAutoKey()
    local function checkBoxFun()
        if armorMatrixVoApi:getAutoKey() == 0 then
            if sAutoKey ~= 0 then
                armorMatrixVoApi:setAutoKey(1)
                self.checkBox:setOpacity(255)
                self.checkBoxBkg:setOpacity(0)
            else
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("armorMatrix_autoLb2"),30)
            end
        else
            armorMatrixVoApi:setAutoKey(0)
            self.checkBox:setOpacity(0)
            self.checkBoxBkg:setOpacity(255)
        end
    end
    local tempLb1 = G_addWrapLb(self.bgLayer, ccp(G_SW/2,210), getlocal("armorMatrix_autoLb"), G_getLS(20,14), G_SW - 160,{anchorCcp=ccp(0.5,0.5),fColor=G_PropertyColor21,lbType="center"})
    local isAuto = armorMatrixVoApi:getAutoKey()
    local checkBoxBkg = G_addSp(self.bgLayer, ccp(G_SW/2-10-G_getW(tempLb1)/2,235), "newUI_select2.png", {anchorCcp=ccp(1,1),callFun=checkBoxFun,layerNum=self.layerNum,touchNum=3})
    self.checkBoxBkg=checkBoxBkg
    self.checkBox = G_addSp(checkBoxBkg, ccp(G_getW(checkBoxBkg)/2,G_getH(checkBoxBkg)/2), "newUI_select1.png", {anchorCcp=ccp(0.5,0.5)})
    if armorMatrixVoApi:getAutoKey() == 0 then
        self.checkBox:setOpacity(0)
        self.checkBoxBkg:setOpacity(255)
    else
        self.checkBoxBkg:setOpacity(0)
        self.checkBox:setOpacity(255)
    end

end

function armorMatrixRecruitDialog:initBottom()

    

    local function recruitFunc(tag,object)
        if G_checkClickEnable()==false then
            do
                self:switchNode()
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
            PlayEffect(audioCfg.mouseClick)
        end

        local type
        local num
        self.currentTag=tag
        if tag<10 then
            type=1
            num=1
        else
            type=2
            if tag==13 then
                num=10
            else
                num=1
            end
        end
        if type~=self.checkIndex then
            return -- 防止 按住一个按键 切换
        end

        -- 判断仓库是否满了
        local isOver,leftNum=armorMatrixVoApi:bagIsOver(num)

        if isOver then
            self:switchNode()
            smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("backstage9050"),nil,self.layerNum+2)
            return
        end

        local gems=playerVoApi:getGems()
        local cosumeCost,free=armorMatrixVoApi:getRecruitCost(type,num)

        -- 金币不足
        if cosumeCost>gems then
            self:switchNode()
            local function onSure()
                G_closeAllCommonDialog()
            end
            GemsNotEnoughDialog(nil,nil,cosumeCost-gems,self.layerNum+2,cosumeCost,onSure)
            do return end
        end
        local function trueRecruit()
            local function refreshCalback(report,isAdd)
                self.isAdd = isAdd
                self.report=report
                playerVoApi:setGems(gems-cosumeCost)
                if self and self.bgLayer then
                    self:refreshCostLbColor()
                    self:setGrayTbColor()
                    self:switchNode(1)
                    self:startAni()
                end
            end
            armorMatrixVoApi:armorRecruitData(free,num,type,refreshCalback)
            if num==1 then
                if type==1 then
                    if free then
                        self.commonFree=true
                    else
                        self.commonFree=false
                    end
                else
                    if free then
                        self.advanceFree=true
                    else
                        self.advanceFree=false
                    end
                end
            end
        end
        local function cancleF()
            self:switchNode()
        end
        local function showtip()
            local tipStr
            if base.harmonyversion == 1 then
                local systemCfg = G_getShenHeAward("armor",true)
                local sureGetReward = FormatItem(systemCfg)[1]
                tipStr = getlocal("harmony_armorMatrix_recruit_des",{cosumeCost,sureGetReward.name})
            else
                tipStr = getlocal("armorMatrix_recruit_des1",{cosumeCost})
            end
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),trueRecruit,getlocal("dialog_title_prompt"),tipStr,nil,self.layerNum+1,nil,nil,cancleF)
        end
        if num==1 then
            if type==1 then
                if (not free) and self.commonFree then
                    showtip()
                else
                    trueRecruit()
                end
            else
                if (not free) and self.advanceFree then
                    showtip()
                else
                    trueRecruit()
                end
            end
        else
            if base.harmonyversion == 1 then
                trueRecruit()
            else
                local function sureCallback()
                    self:disposeRewardLayer()
                    self:refreshBox()
                    self:resert()
                    trueRecruit()
                end
                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sureCallback,getlocal("dialog_title_prompt"),getlocal("sure_To_lottery_Recruit",{cosumeCost}),nil,self.layerNum+2)
            end
        end
        
    end
    self.recruitFunc=recruitFunc

    -- 一抽
    local menuTab1={pic1="newUI_btn8.png",pic2="newUI_btn8.png",lbStr=getlocal("armorMatrix_getBtnLb",{1}),callback=recruitFunc}
    -- 免费
    local menuTab2={pic1="newUI_btn8.png",pic2="newUI_btn8.png",lbStr=getlocal("armorMatrix_getBtnLb",{1}),callback=recruitFunc}

    local menuTab3={pic1="newUI_btn8.png",pic2="newUI_btn8.png",lbStr=getlocal("armorMatrix_getBtnLb",{10}),callback=recruitFunc}
    if base.harmonyversion == 1 then
        -- 一抽
        menuTab1={pic1="newUI_btn8.png",pic2="newUI_btn8.png",lbStr=getlocal("harmony_equiplabBuy",{1}),callback=recruitFunc}
        -- 免费
        menuTab2={pic1="newUI_btn8.png",pic2="newUI_btn8.png",lbStr=getlocal("harmony_equiplabBuy",{1}),callback=recruitFunc}

        menuTab3={pic1="newUI_btn8.png",pic2="newUI_btn8.png",lbStr=getlocal("harmony_equiplabBuy",{10}),callback=recruitFunc}
    end

    local armorCfg=armorMatrixVoApi:getArmorCfg()
    self.nodeTb={}
    local nodeH=150
    self.nodeH=nodeH
    self.freeMenu={}
    self.oneMenu={}
    for i=1,2 do
        local node = CCNode:create()
        node:setAnchorPoint(ccp(0.5,0))
        node:setContentSize(CCSizeMake(G_VisibleSizeWidth,nodeH))
        self.nodeTb[i]=node
        self.bgLayer:addChild(node,3)
        if base.harmonyversion == 1 then
            node:setPosition(G_VisibleSizeWidth/2,30)
            local systemCfg = G_getShenHeAward("armor",true)
            local sureGetReward = FormatItem(systemCfg)[1]
            local addLb = GetTTFLabel(getlocal("harmony_armorMatrix_recruit",{sureGetReward.name}),G_t5)
            -- addLb:setColor(G_ColorYellow2)
            addLb:setAnchorPoint(ccp(0.5,0.5))
            addLb:setPosition(ccp(G_VisibleSizeWidth/2,10))
            node:addChild(addLb)
        else
            node:setPosition(G_VisibleSizeWidth/2,0)
        end

        local nodeSize=node:getContentSize()

        if i==1 then
            for j=1,2 do
                local menuTb
                local pos
                if j==1 then -- 单招
                    menuTb=menuTab1
                    posX=nodeSize.width/2
                else -- 单招免费
                    menuTb=menuTab2
                    posX=nodeSize.width/2
                end
                local menuItem=GetButtonItem(menuTb.pic1,menuTb.pic2,menuTb.pic2,menuTb.callback,j,menuTb.lbStr,22)
                local btnMenu = CCMenu:createWithItem(menuItem)
                node:addChild(btnMenu)
                btnMenu:setTouchPriority(-(self.layerNum-1)*20-4)
                btnMenu:setBSwallowsTouches(true)
                btnMenu:setPosition(posX,nodeSize.height/2)

                local menuItemSize=menuItem:getContentSize()
                if j==1 then
                    self.oneMenu[i]=btnMenu

                    local childH=menuItemSize.height+20
                    local expIcon1=CCSprite:createWithSpriteFrameName("IconGold.png")
                    menuItem:addChild(expIcon1)
                    expIcon1:setPositionY(childH)
                    expIcon1:setAnchorPoint(ccp(0.5,0.5))
                    expIcon1:setTag(21)

                    local moneyCost1=armorCfg.moneyCost1
                    local iconLb1=GetTTFLabel(moneyCost1,G_t11)
                    menuItem:addChild(iconLb1)
                    iconLb1:setPositionY(childH)
                    iconLb1:setAnchorPoint(ccp(0.5,0.5))
                    iconLb1:setTag(22)
                    local gems=playerVoApi:getGems() or 0
                    if moneyCost1>gems then
                        iconLb1:setColor(G_ColorRed)
                    end
                    G_setchildPosX(menuItem,expIcon1,iconLb1)
                elseif j==2 then
                    self.freeMenu[i]=btnMenu

                    local freeLb=GetTTFLabel(getlocal("daily_lotto_tip_2"),22)
                    menuItem:addChild(freeLb)
                    freeLb:setPosition(menuItemSize.width/2,menuItemSize.height+20)
                    freeLb:setAnchorPoint(ccp(0.5,0.5))
                    -- freeLb:setColor(G_ColorGreen)
                end
                -- G_setchildPosX(parent,child1,child2)
            end
        else
            for j=1,3 do
                local menuTb
                local pos
                if j==1 then -- 单招
                    menuTb=menuTab1
                    posX=nodeSize.width*0.25
                elseif j==2 then -- 单招免费
                    menuTb=menuTab2
                    posX=nodeSize.width*0.25
                else -- 十抽
                    menuTb=menuTab3
                    posX=nodeSize.width*0.75
                end
                local menuItem=GetButtonItem(menuTb.pic1,menuTb.pic2,menuTb.pic2,menuTb.callback,10+j,menuTb.lbStr,22)
                local btnMenu = CCMenu:createWithItem(menuItem)
                node:addChild(btnMenu)
                btnMenu:setTouchPriority(-(self.layerNum-1)*20-4)
                btnMenu:setBSwallowsTouches(true)
                btnMenu:setPosition(posX,nodeSize.height/2)

                local menuItemSize=menuItem:getContentSize()
                if j==1 or j==3 then
                    local needCost
                    if j==1 then
                        self.oneMenu[i]=btnMenu
                        needCost=armorCfg.moneyCost2
                    else
                        needCost=armorCfg.moneyCost2*10*armorCfg.discount
                    end
                    local childH=menuItemSize.height+20
                    local expIcon1=CCSprite:createWithSpriteFrameName("IconGold.png")
                    menuItem:addChild(expIcon1)
                    expIcon1:setPositionY(childH)
                    expIcon1:setAnchorPoint(ccp(0.5,0.5))
                    expIcon1:setTag(21)

                    local iconLb1=GetTTFLabel(needCost,G_t11)
                    menuItem:addChild(iconLb1)
                    iconLb1:setPositionY(childH)
                    iconLb1:setAnchorPoint(ccp(0.5,0.5))
                    iconLb1:setTag(22)
                    if j==3 then
                        self.iconLb3=iconLb1
                    end
                    local gems=playerVoApi:getGems() or 0
                    if needCost>gems then
                        iconLb1:setColor(G_ColorRed)
                    end
                    G_setchildPosX(menuItem,expIcon1,iconLb1)
                elseif j==2 then
                    self.freeMenu[i]=btnMenu
                    local freeLb=GetTTFLabel(getlocal("daily_lotto_tip_2"),22)
                    menuItem:addChild(freeLb)
                    freeLb:setPosition(menuItemSize.width/2,menuItemSize.height+20)
                    freeLb:setAnchorPoint(ccp(0.5,0.5))
                    freeLb:setColor(G_ColorGreen)

                end
            end
        end
    end
    
    if self.checkIndex == 1 then
        self.nodeTb[2]:setPositionY(-nodeH*2)
    else
        self.nodeTb[1]:setPositionY(-nodeH*2)
    end

    self:refreshBtn()
end

function armorMatrixRecruitDialog:refreshBtn()
    if self.freeMenu and self.freeMenu[1] then
        local _,freeFlag1,freeNum1,lastTime1=armorMatrixVoApi:getRecruitCost(1,1)
        local _,freeFlag2,freeNum2,lastTime2=armorMatrixVoApi:getRecruitCost(2,1)

        for i=1,2 do
            if i==1 then
                self.freeMenu[i]:setVisible(freeFlag1)
                self.oneMenu[i]:setVisible(not freeFlag1)
            else
                self.freeMenu[i]:setVisible(freeFlag2)
                self.oneMenu[i]:setVisible(not freeFlag2)
            end
        end
        if freeNum1>0 then
            self.timteLbTb[1]:setString(getlocal("armorMatrix_free_num",{freeNum1}))
            if self.checkIndex==1 then
                self.timteLbTb[1]:setColor(G_ColorGreen)
            end
        else
            self.timteLbTb[1]:setString(GetTimeForItemStr(lastTime1-base.serverTime))
        end
        if freeNum2>0 then
            self.timteLbTb[2]:setString(getlocal("armorMatrix_free_num",{freeNum2}))
            if self.checkIndex==2 then
                self.timteLbTb[2]:setColor(G_ColorGreen)
            end
        else
            self.timteLbTb[2]:setString(GetTimeForItemStr(lastTime2-base.serverTime))
        end

        if self.oneMoreFreeMenu and self.oneMoreRecruitMenu then
            if self.currentTag>10 then
                self.oneMoreFreeMenu:setVisible(freeFlag2)
                self.oneMoreRecruitMenu:setVisible(not freeFlag2)
            else
                self.oneMoreFreeMenu:setVisible(freeFlag1)
                self.oneMoreRecruitMenu:setVisible(not freeFlag1)
            end
        end
    end
end

function armorMatrixRecruitDialog:refreshCostLbColor()
    local menuItem1=tolua.cast(self.oneMenu[1]:getChildByTag(2),"CCMenuItem")
    local gems=playerVoApi:getGems() or 0

    if menuItem1 then
        local lb=tolua.cast(menuItem1:getChildByTag(22),"CCLabelTTF")
        if lb then
            local costNum=armorMatrixVoApi:getRecruitCost(1,1)
            if costNum>gems then
                lb:setColor(G_ColorRed)
            else
                lb:setColor(G_ColorWhite)
            end
        end
    end

    local menuItem2=tolua.cast(self.oneMenu[2]:getChildByTag(12),"CCMenuItem")
    if menuItem2 then
        local lb=tolua.cast(menuItem2:getChildByTag(22),"CCLabelTTF")
        if lb then
            local costNum=armorMatrixVoApi:getRecruitCost(2,1)
            if costNum>gems then
                lb:setColor(G_ColorRed)
            else
                lb:setColor(G_ColorWhite)
            end
        end
    end

    if self.iconLb3 then
        local costNum=armorMatrixVoApi:getRecruitCost(2,10)
        if costNum>gems then
            self.iconLb3:setColor(G_ColorRed)
        else
            self.iconLb3:setColor(G_ColorWhite)
        end
    end

end

function armorMatrixRecruitDialog:switchNode(flag)
    local time=0.3
    local function moveTunc(pos,targetSp)
        local moveTo=CCMoveTo:create(time,pos)
        local fadeAc
        if pos.y<0 then
            fadeAc=CCFadeOut:create(time)
        else
            fadeAc=CCFadeIn:create(time)
        end
        local acArray=CCArray:create()
        acArray:addObject(moveTo)
        acArray:addObject(fadeAc)
        local acSpawn=CCSpawn:create(acArray)

        targetSp:runAction(acSpawn)
       
    end
    local pos1=ccp(G_VisibleSizeWidth/2,-self.nodeH*2)
    local pos2=ccp(G_VisibleSizeWidth/2,0)
    if base.harmonyversion == 1 then
        pos2=ccp(G_VisibleSizeWidth/2,30)
    end

    -- 抽奖
    if flag then
        -- 闭合（消失）
        if flag==1 then
            moveTunc(pos1,self.nodeTb[self.checkIndex])
        else -- 展开
            moveTunc(pos2,self.nodeTb[self.checkIndex])
        end
        return
    end

    -- 选择普通或者高级
    if self.checkIndex==1 then

        moveTunc(pos2,self.nodeTb[1])
        moveTunc(pos1,self.nodeTb[2])
    else

        moveTunc(pos1,self.nodeTb[1])
        moveTunc(pos2,self.nodeTb[2])
    end
    self:setGrayTbColor()
    

end

function armorMatrixRecruitDialog:startAni()
    -- 引导下一步
    if(otherGuideMgr.isGuiding and otherGuideMgr.curStep and otherGuideMgr.curStep==30)then
        otherGuideMgr:toNextStep(31)
    end
    self.state=2
    self.touchDialogBg:setIsSallow(true)

    if self.checkIndex==1 then
        self.checkSpTb[2]:setVisible(false)
    else
        self.checkSpTb[1]:setVisible(false)
    end

    local timeSp=self.checkSpTb[self.checkIndex]:getChildByTag(self.checkIndex)
    if timeSp then
        timeSp:setVisible(false)
    end

    self:beginAction()

    if(self.rateBtn)then
        self.rateBtn:setVisible(false)
    end
end

function armorMatrixRecruitDialog:endAni()
    self.state=0
    self.touchDialogBg:setIsSallow(false)
    local checkSp=self.checkSpTb[self.checkIndex]
    checkSp:stopAllActions()
    checkSp:setPositionX(G_VisibleSizeWidth/2)
    checkSp:setScale(1)
    self.downSpTb[1]:stopAllActions()
    self.downSpTb[2]:stopAllActions()
    self.downSpTb[1]:setRotation(180)
    self.downSpTb[2]:setRotation(-180)

    local boxSp=tolua.cast(checkSp:getChildByTag(911),"CCSprite")
    if boxSp then
        boxSp:setVisible(false)
    end

    for i=201,207 do
        local child=checkSp:getChildByTag(i)
        if child then
            child:removeFromParentAndCleanup(true)
        end
    end

    -- if SizeOfTable(self.report)==1 then
    --     self:showOneSerch(self.report)
    -- else
    --     self:showTenSearch(self.report,time)
    -- end
    --G_dayin(self.report)
    self:showGetReward(self.report,self.layerNum+1)
end

function armorMatrixRecruitDialog:beginAction()
    local checkSp=self.checkSpTb[self.checkIndex]
    local posY=checkSp:getPositionY()

    local acArray=CCArray:create()

    local acMove=CCMoveTo:create(0.2,CCPointMake(G_VisibleSizeWidth/2,posY))
    acArray:addObject(acMove)

    local acScale1=CCScaleTo:create(0.2,1.2)
    acArray:addObject(acScale1)

    local acScale2=CCScaleTo:create(0.1,1)
    acArray:addObject(acScale2)

    local function rotateAc(parent,flag)
        local rotateTb={{0.2,230},{0.2,230},{0.2,175},{0.1,185},{0.1,180}}
        for k,v in pairs(rotateTb) do
            local time=v[1]
            local rotation=v[2]
            if flag==2 then
                rotation=-v[2]
            end
            local rotate1=CCRotateTo:create(time,rotation)
            parent:addObject(rotate1)
        end

    end
    -- 臂展动画
    local function folderAc()
        local acArray1=CCArray:create()

        
        local delay1=CCDelayTime:create(0.1)
        acArray1:addObject(delay1)

        rotateAc(acArray1,1)

        local function endAc()
            for i=1,2 do
                local pzFrameName="VSTop1.png" --动画
                local vsPzSp=CCSprite:createWithSpriteFrameName(pzFrameName)
                checkSp:addChild(vsPzSp)
                if i==1 then
                    vsPzSp:setPosition(0,checkSp:getContentSize().height/2+75)
                else
                    vsPzSp:setPosition(checkSp:getContentSize().width,checkSp:getContentSize().height/2+75)
                end

                local pzArr=CCArray:create()
                for kk=1,6 do
                    local nameStr="VSTop"..kk..".png"
                    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                    pzArr:addObject(frame)
                end
                local animation=CCAnimation:createWithSpriteFrames(pzArr)
                animation:setDelayPerUnit(0.05)
                local animate=CCAnimate:create(animation)
                local function Remove()
                    vsPzSp:removeFromParentAndCleanup(true)
                end
                local  animEnd=CCCallFuncN:create(Remove)
                local  pzSeq=CCSequence:createWithTwoActions(animate,animEnd)
                vsPzSp:runAction(pzSeq)
            end

            local function acLight()
                -- local bombSp=CCSprite:createWithSpriteFrameName("armor_recruit_bomb.png")
                -- checkSp:addChild(bombSp)
                -- bombSp:setTag(208)
                -- bombSp:setPosition(checkSp:getContentSize().width/2,15)
                -- local blink = CCBlink:create(1, 3)
                -- local repeatForever=CCRepeatForever:create(blink)
                -- bombSp:runAction(repeatForever)

                local light1=CCSprite:createWithSpriteFrameName("armor_recruit_light.png")
                checkSp:addChild(light1)
                light1:setAnchorPoint(ccp(0.5,0))
                light1:setPosition(checkSp:getContentSize().width/2,0)
                light1:setTag(201)
                light1:setFlipY(true)

                local light2=CCSprite:createWithSpriteFrameName("armor_recruit_light.png")
                checkSp:addChild(light2)
                light2:setAnchorPoint(ccp(0.5,1))
                light2:setPosition(checkSp:getContentSize().width/2,checkSp:getContentSize().height-70)
                -- light2:setFlipY(true)
                light2:setTag(202)
                local moveTo1=CCMoveTo:create(0.3,CCPointMake(checkSp:getContentSize().width/2,checkSp:getContentSize().height-130))
                local acArray1=CCArray:create()
                acArray1:addObject(moveTo1)

                local function remove1()
                    light1:removeFromParentAndCleanup(true)
                end
                local callFunc13=CCCallFunc:create(remove1)
                acArray1:addObject(callFunc13)
                local seq1=CCSequence:create(acArray1)

                light1:runAction(seq1)

                local function remove()
                    light2:removeFromParentAndCleanup(true)
                end
                local acArray2=CCArray:create()
                local moveTo2=CCMoveTo:create(0.35,CCPointMake(checkSp:getContentSize().width/2,80))
                acArray2:addObject(moveTo2)
                local callFunc3=CCCallFunc:create(remove)
                acArray2:addObject(callFunc3)

                local function addPlist1()
                    -- local particleS = CCParticleSystemQuad:create("public/emblem/emblemGlowup1.plist")
                    -- particleS:setPositionType(kCCPositionTypeFree)
                    -- particleS:setPosition(ccp(checkSp:getContentSize().width/2,checkSp:getContentSize().height/2))
                    -- particleS:setAutoRemoveOnFinish(true) -- 自动移除
                    -- checkSp:addChild(particleS,10)
                    -- particleS:setScale(0.4)
                    -- particleS:setTag(206)
                    -- local particleS2 = CCParticleSystemQuad:create("public/emblem/emblemGlowup2.plist")
                    -- particleS2:setPositionType(kCCPositionTypeFree)
                    -- particleS2:setPosition(ccp(checkSp:getContentSize().width/2,checkSp:getContentSize().height/2))
                    -- particleS2:setAutoRemoveOnFinish(true) -- 自动移除
                    -- checkSp:addChild(particleS2,11)
                    -- particleS2:setScale(0.4)
                    -- particleS2:setTag(207)
                end
                local function addPlist2()
                    -- local particleS = CCParticleSystemQuad:create("public/emblem/emblemGlowup3.plist")
                    -- particleS:setPositionType(kCCPositionTypeFree)
                    -- particleS:setPosition(ccp(checkSp:getContentSize().width/2,checkSp:getContentSize().height/2))
                    -- particleS:setAutoRemoveOnFinish(true) -- 自动移除
                    -- checkSp:addChild(particleS,12)
                    -- particleS:setTag(205)
                    -- particleS:setScale(0.4)

                    local delay=CCDelayTime:create(0.4)
                    local function sbEnd()
                        self:endAni()
                    end
                    local callFunc=CCCallFunc:create(sbEnd)
                    local acArr=CCArray:create()
                    -- acArr:addObject(delay)
                    acArr:addObject(callFunc)
                    local seq=CCSequence:create(acArr)
                    checkSp:runAction(seq)
                end
                -- local callFunc1=CCCallFunc:create(addPlist1)
                -- acArray2:addObject(callFunc1)
                -- local delay = CCDelayTime:create(0.5)
                -- acArray2:addObject(delay)
                local callFunc2=CCCallFunc:create(addPlist2)
                acArray2:addObject(callFunc2)

                local seq=CCSequence:create(acArray2)
                light2:runAction(seq)
            end   
            acLight() -- 光 扫射

            local function acLightIng()
                local lightingSp1=CCSprite:createWithSpriteFrameName("armor_recruit_l1.png")
                checkSp:addChild(lightingSp1)
                lightingSp1:setTag(203)
                lightingSp1:setPosition(15,checkSp:getContentSize().height-150)

                local pzArr1=CCArray:create()
                for kk=1,5 do
                    local nameStr="armor_recruit_l"..kk..".png"
                    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                    pzArr1:addObject(frame)
                end
                local animation1=CCAnimation:createWithSpriteFrames(pzArr1)
                animation1:setDelayPerUnit(0.05)
                local animate1=CCAnimate:create(animation1)
                local repeatForever1=CCRepeatForever:create(animate1)
                lightingSp1:runAction(repeatForever1)

                local lightingSp2=CCSprite:createWithSpriteFrameName("armor_recruit_l1.png")
                checkSp:addChild(lightingSp2)
                lightingSp2:setTag(204)
                lightingSp2:setPosition(checkSp:getContentSize().width-15,checkSp:getContentSize().height-150)

                local pzArr2=CCArray:create()
                for kk=5,1,-1 do
                    local nameStr="armor_recruit_l"..kk..".png"
                    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                    pzArr2:addObject(frame)
                end
                local animation2=CCAnimation:createWithSpriteFrames(pzArr2)
                animation2:setDelayPerUnit(0.05)
                local animate2=CCAnimate:create(animation2)
                local repeatForever2=CCRepeatForever:create(animate2)
                lightingSp2:runAction(repeatForever2)
            end
            acLightIng()  -- 闪电   
        end
        local callFunc=CCCallFunc:create(endAc)

        acArray1:addObject(callFunc)
        local seq = CCSequence:create(acArray1)
        self.downSpTb[1]:runAction(seq)

        local acArray2=CCArray:create()
        local delay2=CCDelayTime:create(0.1)
        acArray2:addObject(delay2)

        rotateAc(acArray2,2)

        local seq2 = CCSequence:create(acArray2)
        self.downSpTb[2]:runAction(seq2)
    end
    -- local callFunc=CCCallFunc:create(folderAc)
    -- acArray:addObject(callFunc)

    local seq = CCSequence:create(acArray)
    checkSp:runAction(seq)

    folderAc()

end

function armorMatrixRecruitDialog:resert()
    for i=1,2 do
        self.downSpTb[i]:stopAllActions()
        self.checkSpTb[i]:setScale(0.8)
        self.checkSpTb[i]:setVisible(true)
        self.checkSpTb[i]:stopAllActions()
    end

    self.downSpTb[1]:setRotation(90)
    self.downSpTb[2]:setRotation(-90)

    local checkSize=self.checkSpTb[1]:getContentSize()
    self.checkSpTb[1]:setPositionX(G_VisibleSizeWidth/2-checkSize.width/2)
    self.checkSpTb[2]:setPositionX(G_VisibleSizeWidth/2+checkSize.width/2)
    local timeSp=self.checkSpTb[self.checkIndex]:getChildByTag(self.checkIndex)
    if timeSp then
        timeSp:setVisible(true)
    end
    local boxSp=tolua.cast(self.checkSpTb[self.checkIndex]:getChildByTag(911),"CCSprite")
    if boxSp then
        boxSp:setVisible(true)
    end


end

function armorMatrixRecruitDialog:showGetReward(item,layerNum)
    if self.rewardLayer == nil then
        self.rewardLayer = CCLayer:create()
        self.bgLayer:addChild(self.rewardLayer,layerNum)

        local function callback()
         
        end
        sceneSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function ()end)
        sceneSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
        sceneSp:setAnchorPoint(ccp(0,0))
        sceneSp:setPosition(ccp(0,0))
        sceneSp:setTouchPriority(-(layerNum-1)*20-1)
        self.rewardLayer:addChild(sceneSp)
        -- if G_isIphone5()==true then
        --     sceneSp:setScaleY(1.2)
        -- end
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        local bigBg=LuaCCSprite:createWithFileName("public/superEquip/superEquipGetBigBg.jpg",callback)
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        bigBg:setAnchorPoint(ccp(0.5,0.5))
        bigBg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2))
        self.rewardLayer:addChild(bigBg)
        local fadeTo = CCFadeTo:create(1.5, 100)
        local fadeBack = CCFadeTo:create(1.5, 255)
        local acArr = CCArray:create()
        acArr:addObject(fadeTo)
        acArr:addObject(fadeBack)
        local seq = CCSequence:create(acArr)
        bigBg:runAction(CCRepeatForever:create(seq))
        
        
        local particleS = CCParticleSystemQuad:create("public/superEquip/superEquipGetBg.plist")
        particleS:setPositionType(kCCPositionTypeFree)
        particleS:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2 - 200))
        particleS:setAutoRemoveOnFinish(true) -- 自动移除
        self.rewardLayer:addChild(particleS)
    end
    self:clearChildLayer()
    self.childLayer = CCLayer:create()
    self.rewardLayer:addChild(self.childLayer)
    self.addParticleTb = {}

    local function callback1()
        local particleS = CCParticleSystemQuad:create("public/superEquip/superEquipGlowup1.plist")
        particleS:setPositionType(kCCPositionTypeFree)
        particleS:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2))
        particleS:setAutoRemoveOnFinish(true) -- 自动移除
        self.rewardLayer:addChild(particleS,10)
        table.insert(self.addParticleTb,particleS)
        local particleS2 = CCParticleSystemQuad:create("public/superEquip/superEquipGlowup2.plist")
        particleS2:setPositionType(kCCPositionTypeFree)
        particleS2:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2))
        particleS2:setAutoRemoveOnFinish(true) -- 自动移除
        self.rewardLayer:addChild(particleS2,11)
        table.insert(self.addParticleTb,particleS2)
    end

    local function callback2()
        local particleS = CCParticleSystemQuad:create("public/superEquip/superEquipGlowup3.plist")
        particleS:setPositionType(kCCPositionTypeFree)
        particleS:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2))
        particleS:setAutoRemoveOnFinish(true) -- 自动移除
        self.rewardLayer:addChild(particleS,12)
        table.insert(self.addParticleTb,particleS)
    end

    -- 抽奖的亮晶晶特效
    local function showLotteryStarParticle(parent)
        if parent then
            -- 按钮点击加粒子特效
            local starParticleS = CCParticleSystemQuad:create("public/btnParticle/lotteryStarParticle.plist")
            starParticleS:setPosition(getCenterPoint(parent))
            starParticleS:setScale(1.5)
            parent:addChild(starParticleS,5)
            table.insert(self.addParticleTb,starParticleS)
        end
    end


    -- 抽奖的亮晶晶特效
    local function showBgParticle(parent,pos,order,color)
        if parent then
            local particleName = "public/superEquip/superEquipGetwhite.plist"
            if color == 2 then
                particleName = "public/superEquip/superEquipGetgreen.plist"
            elseif color == 3 then
                particleName = "public/superEquip/superEquipGetblue.plist"
            elseif color == 4 then
                particleName = "public/superEquip/superEquipGetpurple.plist"
            elseif color == 5 then
                particleName = "public/superEquip/superEquipGetyellow.plist"
            end
            local starParticleS = CCParticleSystemQuad:create(particleName)
            starParticleS:setPosition(pos)
            parent:addChild(starParticleS,order)
            table.insert(self.addParticleTb,starParticleS)
        end
    end
    
    
    local callFunc1=CCCallFunc:create(callback1)
    local callFunc2=CCCallFunc:create(callback2)
    

    local acArr=CCArray:create()
    local function callback3()
        local titleBg = CCSprite:createWithSpriteFrameName("attribute_title.png")
        titleBg:setPosition(self.rewardLayer:getContentSize().width/2 + 20,self.rewardLayer:getContentSize().height - 120)
        self.childLayer:addChild(titleBg)

        local gsize = 30
        if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
            gsize = 16
        end

        local lb=GetTTFLabel(getlocal("you_get_title"),G_t9)
        lb:setPosition(ccp(titleBg:getContentSize().width/2-15,titleBg:getContentSize().height/2))
        titleBg:addChild(lb)

        if base.harmonyversion == 1 then
            local num = 10
            if item and SizeOfTable(item)==1 then
                num = 1
            end
            local systemCfg = G_getShenHeAward("armor",true)
            local sureGetReward = FormatItem(systemCfg)[1]
            local addLb=GetTTFLabel(getlocal("sh_activity_equipSearch_buy_award",{sureGetReward.name,sureGetReward.num * num}),G_t5)
            addLb:setPosition(ccp(lb:getPositionX(), lb:getPositionY() - lb:getContentSize().height - 10))
            -- addLb:setColor(G_ColorEquipBlue)
            titleBg:addChild(addLb)

            local addLb = GetTTFLabel(getlocal("harmony_armorMatrix_recruit",{sureGetReward.name}),G_t5)
            addLb:setAnchorPoint(ccp(0.5,0.5))
            -- addLb:setColor(G_ColorYellow2)
            addLb:setPosition(ccp(G_VisibleSizeWidth/2,80))
            self.childLayer:addChild(addLb)
        end

        local lb1PosY = 250
        if item and SizeOfTable(item)==1 then
            lb1PosY = 300
        end
        for k, v in pairs(item) do
            if v.key == "exp" then
                if self.isAdd ~= 0 then
                    local addLb1 = GetTTFLabelWrap(getlocal("armorMatrix_yhdesc"),G_t5,CCSizeMake(G_SW-200,0),kCCVerticalTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
                    addLb1:setAnchorPoint(ccp(0.5,0.5))
                    addLb1:setPosition(ccp(G_VisibleSizeWidth/2,lb1PosY))
                    self.childLayer:addChild(addLb1)
                    break
                end
            end
        end
        

        local function callback31()

            if item and SizeOfTable(item)==1 then
                local function callback1()
                    if G_checkClickEnable()==false then
                        do
                            return
                        end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)
                    -- 引导下一步
                    if(otherGuideMgr.isGuiding and otherGuideMgr.curStep and otherGuideMgr.curStep==31)then
                        otherGuideMgr:toNextStep(32)
                    end
                    self.oneMoreFreeMenu=nil
                    self.oneMoreRecruitMenu=nil
                    self:disposeRewardLayer()
                    self:refreshBox()
                    self:switchNode(2)
                    self:resert()

                    if(self.rateBtn)then
                        self.rateBtn:setVisible(true)
                    end
                end

                local function callback2()
                    PlayEffect(audioCfg.mouseClick)
                    self.oneMoreFreeMenu=nil
                    self.oneMoreRecruitMenu=nil
                    self:disposeRewardLayer()
                    self:refreshBox()
                    self:resert()
                    self.recruitFunc(self.currentTag)

                    if(self.rateBtn)then
                        self.rateBtn:setVisible(true)
                    end
                end

                local freeMenu,recruitMenu,sureMenu=self:addBtnMenu(self.childLayer,callback1,callback2,layerNum)
                freeMenu:setPosition(G_VisibleSizeWidth/2+150,200)
                recruitMenu:setPosition(G_VisibleSizeWidth/2+150,200)
                sureMenu:setPosition(G_VisibleSizeWidth/2-150,200)

                self.oneMoreFreeMenu=freeMenu
                self.oneMoreRecruitMenu=recruitMenu

                self:refreshBtn()
            else

                local function callback1()
                    if G_checkClickEnable()==false then
                        do
                            return
                        end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end
                    self:disposeRewardLayer()
                    self:refreshBox()
                    self:switchNode(2)
                    self:resert()
                end
                local function callback2()
                    -- self:disposeRewardLayer()
                    -- self:refreshBox()
                    -- self:resert()
                    self.recruitFunc(13)
                end
                local menuItem={}
                menuItem[1]=GetButtonItem("newUI_btn5.png","newUI_btn5.png","newUI_btn5.png",callback1,nil,getlocal("confirm"),22)
                if base.harmonyversion == 1 then
                    menuItem[2]=GetButtonItem("newUI_btn4.png","newUI_btn4.png","newUI_btn4.png",callback2,nil,getlocal("harmony_equiplabBuy",{10}),22)
                else
                    menuItem[2]=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",callback2,nil,getlocal("armorMatrix_getBtnLb",{10}),22)
                end
                local btnMenu = CCMenu:create()
                
                btnMenu:addChild(menuItem[1])
                btnMenu:addChild(menuItem[2])
                
                btnMenu:alignItemsHorizontallyWithPadding(160)
                self.childLayer:addChild(btnMenu)
                btnMenu:setTouchPriority(-(layerNum-1)*20-4)
                btnMenu:setBSwallowsTouches(true)
                btnMenu:setPositionY(140) 
                btnMenu:setTag(101)

                local costNum=armorMatrixVoApi:getRecruitCost(2,10)
                local costLb=GetTTFLabel(costNum,G_t11)
                costLb:setAnchorPoint(ccp(0,0.5))
                costLb:setPosition(ccp(menuItem[2]:getContentSize().width/2-10,menuItem[2]:getContentSize().height+20))
                menuItem[2]:addChild(costLb)
                local gems=playerVoApi:getGems() or 0
                if costNum>gems then
                    costLb:setColor(G_ColorRed)
                end

                local goldIcon = CCSprite:createWithSpriteFrameName("IconGold.png")
                goldIcon:setAnchorPoint(ccp(1,0.5))
                goldIcon:setPosition(menuItem[2]:getContentSize().width/2-10,menuItem[2]:getContentSize().height+20)
                menuItem[2]:addChild(goldIcon,1)
            end

        end
        local posCfg,iconSc
        if SizeOfTable(item) == 1 then
            posCfg = {ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2+50)}
            iconSc= 1
        else
            posCfg = {}
            local subH = 170
            local jiageH=150
            if(G_isIphone5() == true or G_isIphoneX() == true)then
                jiageH=170
                subH=subH+90
            else
                subH=subH+60
            end
            for k=1,10 do
                local i=math.ceil(k/3)
                local j=k%3
                if j==0 then
                    j=3
                end
                local pos=ccp(68+(j-1)*200+50, G_VisibleSizeHeight-subH-(i-1)*jiageH)
                if k==10 then
                    pos=ccp(68+(2-1)*200+50, G_VisibleSizeHeight-subH-(i-1)*jiageH)
                end
                table.insert(posCfg,pos)
            end
            iconSc= 1
        end

        local index = 1
        local equipIdTb = {}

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
            smallDialog:init(layerNum+1,equipIdTb[tag],4)
        end

        local gsize = 28
        if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
            gsize = 20
        end
        for k,v in pairs(item) do
            local mIcon
            if v.type == "am" then
                mIcon=G_getItemIcon(v,100,true,layerNum)
                mIcon:setTouchPriority(-(layerNum-1)*20-5)
                table.insert(equipIdTb,v.key)
            end
            mIcon:setTag(index)

            if v.type=="am" and v.key=="exp" then
                local lvBg=CCSprite:createWithSpriteFrameName("amHeaderBg.png")
                lvBg:setAnchorPoint(ccp(1,0))
                lvBg:setPosition(ccp(mIcon:getContentSize().width-6,7))
                lvBg:setFlipX(true)
                mIcon:addChild(lvBg)
                local numLb=GetTTFLabel(FormatNumber(v.num),G_t11)
                numLb:setAnchorPoint(ccp(1,0))
                numLb:setPosition(ccp(mIcon:getContentSize().width-12,7))
                mIcon:addChild(numLb,1)
                lvBg:setScaleX((numLb:getContentSize().width+25)/lvBg:getContentSize().width)
                lvBg:setScaleY(numLb:getContentSize().height/lvBg:getContentSize().height)
            end

            local nameStr=v.name

            local fsize = 22
            if G_getCurChoseLanguage() ~="cn" and G_getCurChoseLanguage() ~="tw"then
                fsize=16
            end
            local nameLb = GetTTFLabelWrap(nameStr,G_t5,CCSizeMake(160,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
            nameLb:setAnchorPoint(ccp(0.5,1))
            nameLb:setPosition(ccp(mIcon:getContentSize().width/2,0))
            mIcon:addChild(nameLb)

            local color
            if v.type=="am" then
                if v.key~="exp" then
                    local cfg=armorMatrixVoApi:getCfgByMid(v.key)
                    color = cfg.quality
                    nameLb:setColor(armorMatrixVoApi:getColorByQuality(cfg.quality))
                end
            end

            if mIcon then
                mIcon:setScale(0)
                mIcon:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2))
                self.childLayer:addChild(mIcon,20+index)
                local ccMoveTo = CCMoveTo:create(0.2,posCfg[index])
                local ccScaleTo = CCScaleTo:create(0.2,iconSc)
                local callFunc3=CCCallFuncN:create(callback31)
                local moveAndScaleArr=CCArray:create()
                moveAndScaleArr:addObject(ccMoveTo)
                moveAndScaleArr:addObject(ccScaleTo)
                local moveAndScaleSpawn=CCSpawn:create(moveAndScaleArr)
                local function addParticle(icon)
                    if color~=nil and color>3 then 
                        local tag = icon:getTag()
                        showLotteryStarParticle(icon)
                        showBgParticle(self.childLayer,ccp(icon:getPosition()),(10+tag),color)
                    end
                end
                local callFunParticle = CCCallFuncN:create(addParticle)
                local iconAcArr=CCArray:create()
                iconAcArr:addObject(moveAndScaleSpawn)
                iconAcArr:addObject(callFunParticle)
                index = index + 1
                if index > SizeOfTable(item) then
                    index = 1
                    iconAcArr:addObject(callFunc3)
                end  
                local seq=CCSequence:create(iconAcArr)
                mIcon:runAction(seq)
            end
        end
        
    end
    local callFunc3=CCCallFunc:create(callback3)
    local delay = CCDelayTime:create(0.5)
    acArr:addObject(callFunc1)
    acArr:addObject(delay)
    acArr:addObject(callFunc2)
    acArr:addObject(callFunc3)
    local seq=CCSequence:create(acArr)
    self.rewardLayer:runAction(seq)

end

function armorMatrixRecruitDialog:clearChildLayer()
    if self.addParticleTb then
        for k,v in pairs(self.addParticleTb) do
            if v and v.parent then
                v:removeFromParentAndCleanup(true)
                v = nil
            end 
        end
        self.addParticleTb = nil
    end
    
    if self.childLayer then
        self.childLayer:removeAllChildrenWithCleanup(true)
        self.childLayer:removeFromParentAndCleanup(true)
        self.childLayer = nil
    end
end

function armorMatrixRecruitDialog:disposeRewardLayer()
    
    
    if self.addParticleTb then
        for k,v in pairs(self.addParticleTb) do
            if v and v.parent then
                v:removeFromParentAndCleanup(true)
                v = nil
            end 
        end
        self.addParticleTb = nil
    end
    
    if self.childLayer then
        self.childLayer:removeAllChildrenWithCleanup(true)
        self.childLayer:removeFromParentAndCleanup(true)
        self.childLayer = nil
    end
    
    if self.rewardLayer then
        self.rewardLayer:removeAllChildrenWithCleanup(true)                   
        self.rewardLayer:removeFromParentAndCleanup(true)
        self.rewardLayer = nil
    end
end

function armorMatrixRecruitDialog:addBtnMenu(parent,callback1,callback2,layerNum)

    local function onSure()
        if callback1 then
            callback1()
        end
    end
    local sureItem=GetButtonItem("newUI_btn5.png","newUI_btn5.png","newUI_btn5.png",onSure,nil,getlocal("confirm"),22)
    local sureMenu = CCMenu:createWithItem(sureItem)
    parent:addChild(sureMenu)
    sureMenu:setTouchPriority(-(layerNum-1)*20-4)
    sureMenu:setBSwallowsTouches(true)

    local function onRecruit()
        if callback2 then
            callback2()
        end
    end
    local freeItem
    if base.harmonyversion == 1 then
        freeItem=GetButtonItem("newUI_btn4.png","newUI_btn4.png","newUI_btn4.png",onRecruit,nil,getlocal("harmony_equiplabBuy",{1}),22)
    else
        freeItem=GetButtonItem("newUI_btn5.png","newUI_btn5.png","newUI_btn5.png",onRecruit,nil,getlocal("armorMatrix_getBtnLb",{1}),22)
    end
    local freeMenu = CCMenu:createWithItem(freeItem)
    parent:addChild(freeMenu)
    freeMenu:setTouchPriority(-(layerNum-1)*20-4)
    freeMenu:setBSwallowsTouches(true)

    local menuItemSize=freeItem:getContentSize()
    local childH=menuItemSize.height+20

    local freeLb=GetTTFLabel(getlocal("daily_lotto_tip_2"),G_t13)
    freeItem:addChild(freeLb)
    freeLb:setPosition(menuItemSize.width/2,menuItemSize.height+20)
    freeLb:setAnchorPoint(ccp(0.5,0.5))       

    local recruitItem
    if base.harmonyversion == 1 then
        recruitItem=GetButtonItem("newUI_btn4.png","newUI_btn4.png","newUI_btn4.png",onRecruit,nil,getlocal("harmony_equiplabBuy",{1}),22)
    else
        recruitItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",onRecruit,nil,getlocal("armorMatrix_getBtnLb",{1}),22)
    end

    local recruitMenu = CCMenu:createWithItem(recruitItem)
    parent:addChild(recruitMenu)
    recruitMenu:setTouchPriority(-(layerNum-1)*20-4)
    recruitMenu:setBSwallowsTouches(true)

    local expIcon1=CCSprite:createWithSpriteFrameName("IconGold.png")
    recruitItem:addChild(expIcon1)
    expIcon1:setPositionY(childH)
    expIcon1:setAnchorPoint(ccp(0.5,0.5))
    expIcon1:setTag(21)

    local needCost
    if self.currentTag<10 then
        needCost=armorMatrixVoApi:getRecruitCost(1,1)
    else
        needCost=armorMatrixVoApi:getRecruitCost(2,1)
    end
    local iconLb1=GetTTFLabel(needCost,G_t11)
    recruitItem:addChild(iconLb1)
    iconLb1:setPositionY(childH)
    iconLb1:setAnchorPoint(ccp(0.5,0.5))
    iconLb1:setTag(22)
    local gems=playerVoApi:getGems() or 0
    if needCost>gems then
        iconLb1:setColor(G_ColorRed)
    end
    G_setchildPosX(recruitItem,expIcon1,iconLb1)
    local gems=playerVoApi:getGems() or 0
    if needCost>gems then
        iconLb1:setColor(G_ColorRed)
    end

    return freeMenu,recruitMenu,sureMenu
end

function armorMatrixRecruitDialog:refreshBox()
    -- local boxSp=tolua.cast(self.checkSpTb[self.checkIndex]:getChildByTag(911),"CCSprite")
    -- if boxSp then
    --     boxSp:setVisible(true)
    -- end
end



function armorMatrixRecruitDialog:runSelectAc(parentBg)
    local pzFrameName="armor_recruit_select1.png"
    local metalSp1=CCSprite:createWithSpriteFrameName(pzFrameName)
    metalSp1:setAnchorPoint(ccp(0.5,0.5))
    metalSp1:setPosition(getCenterPoint(parentBg))
    parentBg:addChild(metalSp1,4)
    metalSp1:setTag(2001)
    metalSp1:setVisible(false)

    local metalSp2=CCSprite:createWithSpriteFrameName("armor_recruit_select2.png")
    metalSp2:setAnchorPoint(ccp(0.5,0.5))
    metalSp2:setPosition(getCenterPoint(parentBg))
    parentBg:addChild(metalSp2,4)
    metalSp2:setTag(2002) 
    metalSp2:setVisible(false)

    local function visivleFunc(target,visivle)
        target:setVisible(visivle)
    end

    local function callback1()
        visivleFunc(metalSp1,true)
    end
    local callFunc1=CCCallFunc:create(callback1)
    local delay1=CCDelayTime:create(0.08)

    local function callback2()
        visivleFunc(metalSp1,false)
    end
    local callFunc2=CCCallFunc:create(callback2)
    local delay2=CCDelayTime:create(0.08)

    local function callback3()
        visivleFunc(metalSp2,true)
    end
    local callFunc3=CCCallFunc:create(callback3)
    local delay3=CCDelayTime:create(0.08)

    local function callback4()
        visivleFunc(metalSp2,false)
    end
    local callFunc4=CCCallFunc:create(callback4)
    local delay4=CCDelayTime:create(1)

    local acArr=CCArray:create()
    acArr:addObject(callFunc1)
    acArr:addObject(delay1)
    acArr:addObject(callFunc2)
    acArr:addObject(delay2)
    acArr:addObject(callFunc3)
    acArr:addObject(delay3)
    acArr:addObject(callFunc4)
    acArr:addObject(delay4)
    
    local seq=CCSequence:create(acArr)
    local repeatForever=CCRepeatForever:create(seq)
    repeatForever:setTag(100)

    parentBg:runAction(repeatForever)

end
function armorMatrixRecruitDialog:deleteSelectAc(parentBg)
    parentBg:stopActionByTag(100)

    local child = parentBg:getChildByTag(2001)
    if child then
        child:removeFromParentAndCleanup(true)
    end
    local child = parentBg:getChildByTag(2002)
    if child then
        child:removeFromParentAndCleanup(true)
    end
end

function armorMatrixRecruitDialog:setGrayTbColor()
    if self.checkIndex==1 then
        for k,v in pairs(self.grayTb2) do
            if v then
                v:setColor(G_ColorGray)
            end
            if self.grayTb1[k] then
                self.grayTb1[k]:setColor(G_ColorWhite)
            end
        end
        if self.leftPurpleLb and self.leftPurpleLb.setVisible then
            self.leftPurpleLb:setVisible(false)
            if self.leftPurpleLb.setString then
                self.leftPurpleLb:setString(getlocal("armorMatrix_recruit_left_count",{armorMatrixVoApi:getLeftCountForPurple()}))
            end
        end
    else
        for k,v in pairs(self.grayTb2) do
            if v then
                v:setColor(G_ColorWhite)
            end
            if self.grayTb1[k] then
                self.grayTb1[k]:setColor(G_ColorGray)
            end
        end
        if self.leftPurpleLb and self.leftPurpleLb.setVisible then
            self.leftPurpleLb:setVisible(true)
            if self.leftPurpleLb.setString then
                self.leftPurpleLb:setString(getlocal("armorMatrix_recruit_left_count",{armorMatrixVoApi:getLeftCountForPurple()}))
            end
        end
    end
    self:refreshBtn()
end

function armorMatrixRecruitDialog:fastTick()
    if self.state==3 then
        self:endAni()
    end      
end


function armorMatrixRecruitDialog:tick()
   self:refreshBtn()
end

function armorMatrixRecruitDialog:dispose()
    -- G_rp("public/armorMatrix/armorMatrixImage")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/superEquip/superEquipGetBigBg.jpg")
    self.leftPurpleLb = nil
    -- 引导下一步
    if(otherGuideMgr.isGuiding and otherGuideMgr.curStep and otherGuideMgr.curStep==32)then
        otherGuideMgr:toNextStep(33)
    end
end

