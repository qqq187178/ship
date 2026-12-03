acAnniversary2Tab3=commonDialog:new()

function acAnniversary2Tab3:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function acAnniversary2Tab3:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self.daySignTb={}--连续充值
    self.daySignLbTb={}--连续充值
    self.payBtnTb={}
    self.getBtnTb={}
    self.callLbTb={}

    self:initTableView()
    return self.bgLayer
end

function acAnniversary2Tab3:initTableView()
    local yPosOffset = 0
    if G_isIphone5()==true or G_isIphoneX()==true then
        yPosOffset=1136-960
    end

    local vo=acAnniversary2VoApi:getAcVo()
    local payDayNum=vo.lx or 0 --连续充值次数
    local payDayIsDraw=vo.lxr or 0--连续充值领没领取奖励  1 已领取 0 未领取
    local payDrawNum1=vo.sn--单次充值可领奖次数
    local payDrawedNum2=vo.gn--累计充值已经领取次数
    local payDrawNum2=math.max(0,math.floor(vo.gem/vo.rechargeNum[2])-payDrawedNum2)--累计充值可领取次数
    local payTotalNum=vo.gem--累计充值钻石
    local zhaoHuiStr=vo.ic--活跃玩家的邀请码
    local yaoQing_curNum=SizeOfTable(vo.bd)--邀请玩家数量
    local yaoQing_maxNum=vo.callbackGetLimit--邀请玩家奖励上限
    local yaoQing_payCanDrawNum=vo.returncharge--可领取回归玩家充值奖励次数
    local payerType=vo.u--1流失玩家 2活跃玩家
    local photoPic=playerVoApi:getPic()--头像图片
    local lastPayTime=vo.lt
    local isToday=G_isToday(lastPayTime)
    local yaoqing_drawNum=vo.bn--邀请玩家领取了的次数
    local yaoqing_canNum=math.min(yaoQing_maxNum-yaoqing_drawNum,yaoQing_curNum-yaoqing_drawNum)
    local yaoQiing_payMaxNum=vo.callrechargeGetLimit--邀请玩家充值奖励领取上限
    local yaoQing_payDrawNum=vo.rcn
    local yaoqing_payNum_chong=vo.returnRecharge
    local chongRewardTb=FormatItem(vo.rechargeGet)

    local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("acAnni_commonBg.png",CCRect(24,24,54,4),function()end)
    backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth-40,145))
    backSprie:setAnchorPoint(ccp(0.5,1))
    backSprie:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight - 210))
    backSprie:setTouchPriority(-(self.layerNum-1)*20-4)
    backSprie:setIsSallow(true)
    self.bgLayer:addChild(backSprie)

    local messageLabel=GetTTFLabelWrap(getlocal("ac_anniversary2_charge_reward_desc2"),18,CCSizeMake(380,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    messageLabel:setAnchorPoint(ccp(0,1))
    messageLabel:setPosition(ccp(200, G_VisibleSizeHeight-325))
    self.bgLayer:addChild(messageLabel)
    messageLabel:setColor(ccc3(127,167,166))

    local desTv,desLabel=G_LabelTableView(CCSizeMake(400,50),getlocal("ac_anniversary2_charge_reward_desc1"),18,kCCTextAlignmentLeft)
    self.bgLayer:addChild(desTv)
    desTv:setPosition(ccp(200,G_VisibleSizeHeight-270))
    desTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    desTv:setMaxDisToBottomOrTop(100)
    desLabel:setColor(ccc3(243,209,92))

    local photoSp1Bg = CCSprite:createWithSpriteFrameName("changePicBg.png")
    photoSp1Bg:setPosition(ccp(80,G_VisibleSizeHeight-270))
    self.bgLayer:addChild(photoSp1Bg)
    photoSp1Bg:setScale(85/photoSp1Bg:getContentSize().width)

    local upReward=FormatItem(vo.rechargeGet)

    local pic1=chongRewardTb[2].pic
    upReward[2].iconbg=""
    local photoSp1 = G_getItemIcon(upReward[2],85,true,self.layerNum)
    photoSp1:setTouchPriority(-(self.layerNum-1)*20-5)
    -- local photoSp1 = CCSprite:createWithSpriteFrameName(pic1)
    photoSp1:setPosition(ccp(80,G_VisibleSizeHeight-270))
    self.bgLayer:addChild(photoSp1)
    photoSp1:setScale(85/photoSp1:getContentSize().width)

    -- local photoSp1Frame = CCSprite:createWithSpriteFrameName("playerPhoto_b2.png")
    -- photoSp1Frame:setPosition(ccp(80,G_VisibleSizeHeight-270))
    -- self.bgLayer:addChild(photoSp1Frame)
    -- photoSp1Frame:setScale(85/photoSp1Frame:getContentSize().width)

    local photoSp2Bg = CCSprite:createWithSpriteFrameName("equipBg_blue.png")
    photoSp2Bg:setPosition(ccp(155,G_VisibleSizeHeight-295))
    self.bgLayer:addChild(photoSp2Bg)
    photoSp2Bg:setScale(85/photoSp2Bg:getContentSize().width)
    
    local pic2=chongRewardTb[1].pic
    local photoSp2 = G_getItemIcon(upReward[1],85,true,self.layerNum)
    photoSp2:setTouchPriority(-(self.layerNum-1)*20-5)
    -- local photoSp2 = CCSprite:createWithSpriteFrameName(pic2)
    photoSp2:setPosition(ccp(155,G_VisibleSizeHeight-295))
    self.bgLayer:addChild(photoSp2)
    photoSp2:setScale(85/photoSp2:getContentSize().width)

    local numLabel=GetTTFLabel("x"..chongRewardTb[1].num,20)
    numLabel:setAnchorPoint(ccp(1,0))
    numLabel:setPosition(photoSp2:getContentSize().width-10,0)
    photoSp2:addChild(numLabel,1)

    local daySize=20
    if G_isLongLanguage() then
        daySize=16
    end
    for i=1,3 do
        local dayLb=GetTTFLabel(getlocal("ac_anniversary2_day",{i}),daySize)
        dayLb:setAnchorPoint(ccp(0.5,0.5))
        dayLb:setPosition(ccp(258+(i-1)*80, G_VisibleSizeHeight-295))
        self.bgLayer:addChild(dayLb)
        self.daySignLbTb[i]=dayLb

        local daySign=CCSprite:createWithSpriteFrameName("acGqlh_sign.png")
        daySign:setAnchorPoint(ccp(0.5,1))
        daySign:setPosition(ccp(258+(i-1)*80, G_VisibleSizeHeight-295-5))
        self.bgLayer:addChild(daySign,2)
        daySign:setScale(0.5)
        self.daySignTb[i]=daySign
    end

    local function goCharge()
        local vo=acAnniversary2VoApi:getAcVo()
        local payDayNum=vo.lx or 0 --连续充值次数
        local payDayIsDraw=vo.lxr or 0--连续充值领没领取奖励  1 已领取 0 未领取
        if payDayIsDraw==0 then
            if payDayNum>=3 then
                local function realSwitchSubTab(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true and sData.data.anniversary2 then
                        acAnniversary2VoApi:updata(sData.data.anniversary2)
                        self:updateUI2()
                        FormatItem2(sData.data.anniversary2.reward,true,true)
                    end
                end
                socketHelper:anniversary2_lxreward(realSwitchSubTab)
            else
                vipVoApi:showRechargeDialog(self.layerNum+1)
            end
        end
    end
    local arSize=28
    if G_isLongLanguage() then
        arSize=25
    end
    local goChargeBtn=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall.png",goCharge,nil,getlocal("ac_anniversary2_btn_gocharge"),arSize,11)
    goChargeBtn:setAnchorPoint(ccp(0.5,0.5))
    goChargeBtn:setScale(0.7)
    local goChargeMenu=CCMenu:createWithItem(goChargeBtn)
    goChargeMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    goChargeMenu:setPosition(ccp(530,G_VisibleSizeHeight-300))
    self.bgLayer:addChild(goChargeMenu)
    self.goChargeBtn=goChargeBtn

    for i=1,2 do
        local backSprie=CCSprite:createWithSpriteFrameName("acAnni_tab3MidBg.png")
        backSprie:setAnchorPoint(ccp(0.5,1))
        backSprie:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight - 365 -yPosOffset/4 -(i-1)*(140--[[+yPosOffset/4]])))
        self.bgLayer:addChild(backSprie)

        local lb=GetTTFLabelWrap(getlocal("ac_anniversary2_charge_reward_sub_desc"..i,{vo.rechargeNum[i]}),18,CCSizeMake(560,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        lb:setPosition(ccp(50,G_VisibleSizeHeight-387-yPosOffset/4-(i-1)*(140--[[+yPosOffset/4]])))
        lb:setAnchorPoint(ccp(0,0.5))
        self.bgLayer:addChild(lb)
        if i==2 then
            self.leijiLb=lb
        end

        local acVo=acAnniversary2VoApi:getAcVo()
        local award
        if(i==1)then
            award=FormatItem(acVo.recharge1,nil,true)
        elseif(i==2)then
            award=FormatItem(acVo.recharge2,nil,true)
        end
        for j=1,#award do
            local icon,iconScale=G_getItemIcon(award[j],56,true,self.layerNum)
            icon:setTouchPriority(-(self.layerNum-1)*20-5)
            icon:setAnchorPoint(ccp(0,0))
            icon:setPosition(ccp(50+(j-1)*65,G_VisibleSizeHeight-482-yPosOffset/4-(i-1)*(143--[[+yPosOffset/4]])))
            self.bgLayer:addChild(icon)

            local numLabel=GetTTFLabel("x"..award[j].num,18/iconScale)
            numLabel:setAnchorPoint(ccp(1,0))
            numLabel:setPosition(icon:getContentSize().width-10,-5)
            icon:addChild(numLabel,1)
        end

        local function getCallback(tag,object)
            local function realSwitchSubTab(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.anniversary2 then
                    acAnniversary2VoApi:updata(sData.data.anniversary2)
                    self:updateUI2()
                    FormatItem2(sData.data.anniversary2.reward,true,true)
                end
            end
            local vo=acAnniversary2VoApi:getAcVo()
            local payDrawNum1=vo.sn--单次充值可领奖次数
            local payDrawedNum2=vo.gn--累计充值已经领取次数
            local payDrawNum2=math.max(0,math.floor(vo.gem/vo.rechargeNum[2])-payDrawedNum2)--累计充值可领取次数
            if tag==1 then
                if payDrawNum1>0 then
                    socketHelper:anniversary2_sigreward(realSwitchSubTab)
                else
                    vipVoApi:showRechargeDialog(self.layerNum+1)
                end
            else
                if payDrawNum2>0 then
                    socketHelper:anniversary2_chargereward(realSwitchSubTab)
                else
                    vipVoApi:showRechargeDialog(self.layerNum+1)
                end
            end
        end
        local arSize=30
        if G_isLongLanguage() then
            arSize=25
        end
        local getBtn=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall.png",getCallback,i,getlocal("ac_anniversary2_btn_get"),arSize,11)
        getBtn:setAnchorPoint(ccp(0.5,0.5))
        getBtn:setScale(0.7)
        local getMenu=CCMenu:createWithItem(getBtn)
        getMenu:setTouchPriority(-(self.layerNum-1)*20-4)
        getMenu:setPosition(ccp(530,G_VisibleSizeHeight-455-yPosOffset/4-(i-1)*(142--[[+yPosOffset/4]])))
        self.bgLayer:addChild(getMenu)
        self.payBtnTb[i]=getBtn
    end

    if payerType==2 then
        local downBg=LuaCCScale9Sprite:createWithSpriteFrameName("CorpsLevel.png",CCRect(65, 25, 1, 1),function()end)
        downBg:setContentSize(CCSizeMake(578,285))
        downBg:setAnchorPoint(ccp(0.5,1))
        downBg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight - 648-yPosOffset/2))
        self.bgLayer:addChild(downBg)

        local callbackDescLb=GetTTFLabel(getlocal("ac_anniversary2_callback_desc"),18)
        callbackDescLb:setAnchorPoint(ccp(0.5,0.5))
        callbackDescLb:setPosition(ccp(G_VisibleSizeWidth/2, G_VisibleSizeHeight-666-yPosOffset/2))
        self.bgLayer:addChild(callbackDescLb)
        callbackDescLb:setColor(ccc3(255,229,10))

        local size=30
        if G_isLongLanguage() then
            size=18
        end
        local callbackDescLb=GetTTFLabelWrap(getlocal("ac_anniversary2_callback_code"),size,CCSizeMake(150,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        callbackDescLb:setAnchorPoint(ccp(0.5,0.5))
        callbackDescLb:setPosition(ccp(110, G_VisibleSizeHeight-700-yPosOffset/2))
        self.bgLayer:addChild(callbackDescLb)
        callbackDescLb:setColor(ccc3(239,205,152))

        local codeBg=LuaCCScale9Sprite:createWithSpriteFrameName("acAnni_codeBg.png",CCRect(2,2,16,16),function()end)
        codeBg:setContentSize(CCSizeMake(300,40))
        codeBg:setAnchorPoint(ccp(0.5,1))
        codeBg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight - 680-yPosOffset/2))
        self.bgLayer:addChild(codeBg)

        local codeLb=GetTTFLabel(zhaoHuiStr,25)
        codeLb:setAnchorPoint(ccp(0.5,0.5))
        codeLb:setPosition(ccp(codeBg:getContentSize().width*0.5,codeBg:getContentSize().height*0.5))
        codeBg:addChild(codeLb)

        self:addTextField(zhaoHuiStr)

        for i=1,2 do
            local lb=GetTTFLabelWrap("",18,CCSizeMake(560,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            lb:setPosition(ccp(50,G_VisibleSizeHeight-740-yPosOffset/2-(i-1)*105))
            lb:setAnchorPoint(ccp(0,0.5))
            self.bgLayer:addChild(lb)
            lb:setColor(ccc3(101,227,254))
            self.callLbTb[i]=lb

            local acVo=acAnniversary2VoApi:getAcVo()
            local award
            if(i==1)then
                award=FormatItem(acVo.callbackGet,nil,true)
            elseif(i==2)then
                award=FormatItem(acVo.callrechargeGet,nil,true)
            end
            for j=1,#award do
                local icon,iconScale=G_getItemIcon(award[j],56,true,self.layerNum)
                icon:setTouchPriority(-(self.layerNum-1)*20-5)
                icon:setAnchorPoint(ccp(0,0))
                icon:setPosition(ccp(50+(j-1)*65,G_VisibleSizeHeight-823-yPosOffset/2-(i-1)*98))
                self.bgLayer:addChild(icon)

                local numLabel=GetTTFLabel("x"..award[j].num,18/iconScale)
                numLabel:setAnchorPoint(ccp(1,0))
                numLabel:setPosition(icon:getContentSize().width-10,-5)
                icon:addChild(numLabel,1)
            end

            local function getCallback(tag,object)
                local function realSwitchSubTab(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true and sData.data.anniversary2 then
                        acAnniversary2VoApi:updata(sData.data.anniversary2)
                        self:updateUI2()
                        FormatItem2(sData.data.anniversary2.reward,true,true)
                    end
                end
                if tag==1 then
                    socketHelper:anniversary2_backreward(realSwitchSubTab)
                else
                    socketHelper:anniversary2_returncharge(realSwitchSubTab)
                end
            end
            local getBtn=GetButtonItem("acWqyf_btn1.png","acWqyf_btn2.png","acWqyf_btn2.png",getCallback,i,getlocal("ac_anniversary2_btn_get"),22,11)
            getBtn:setAnchorPoint(ccp(0.5,0.5))
            local getMenu=CCMenu:createWithItem(getBtn)
            getMenu:setTouchPriority(-(self.layerNum-1)*20-4)
            getMenu:setPosition(ccp(530,G_VisibleSizeHeight-800-yPosOffset/2-(i-1)*93))
            self.bgLayer:addChild(getMenu)
            self.getBtnTb[i]=getBtn
        end
    else
        local downBg=LuaCCScale9Sprite:createWithSpriteFrameName("CorpsLevel.png",CCRect(65, 25, 1, 1),function()end)
        downBg:setContentSize(CCSizeMake(578,285))
        downBg:setAnchorPoint(ccp(0.5,1))
        downBg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight - 648-yPosOffset/2))
        self.bgLayer:addChild(downBg)

        local size=30
        if G_isLongLanguage() then
            size=18
        end
        local callbackDescLb=GetTTFLabelWrap(getlocal("ac_anniversary2_callback_code"),size,CCSizeMake(150,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        callbackDescLb:setAnchorPoint(ccp(0.5,0.5))
        callbackDescLb:setPosition(ccp(110, G_VisibleSizeHeight-700-yPosOffset/2))
        self.bgLayer:addChild(callbackDescLb)
        callbackDescLb:setColor(ccc3(239,205,152))

        local function bindBtnCallback(tag,object)
            PlayEffect(audioCfg.mouseClick)
            local inputStr=self.inputLb:getString()
            if(inputStr=="" or inputStr==nil)then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_anniversary2_callback_nobody"),30)
                return 
            end

            local acVo=acAnniversary2VoApi:getAcVo()
            local function bindCallback(fn,data)
                local ret,sData=base:checkServerData(data)
                print_r(sData,"bindCallback")
                if ret==true then
                    acVo:updateSpecialData(sData.data.anniversary2)
                    if(next(sData.data.anniversary2.bd[1])~=nil)then
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_anniversary2_callback_bd"),30)
                    end
                    self:updateUI2()
                end
            end
            socketHelper:anniversary2_bind(inputStr,bindCallback)
        end
        local bindBtn=GetButtonItem("acWqyf_btn1.png","acWqyf_btn2.png","acWqyf_btn2.png",bindBtnCallback,i,getlocal("ac_anniversary2_btn_callback"),22,99)
        bindBtn:setAnchorPoint(ccp(0.5,0.5))
        local bindMenu=CCMenu:createWithItem(bindBtn)
        bindMenu:setTouchPriority(-(self.layerNum-1)*20-4)
        bindMenu:setPosition(ccp(530,G_VisibleSizeHeight-700-yPosOffset/2))
        self.bgLayer:addChild(bindMenu)
        self.bindBtn=bindBtn

        self:addTextField()
        local returnGetDescLb=GetTTFLabelWrap(getlocal("ac_anniversary2_callback_nobody"),18,CCSizeMake(560,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        returnGetDescLb:setAnchorPoint(ccp(0,0.5))
        returnGetDescLb:setPosition(ccp(50, G_VisibleSizeHeight-755-yPosOffset/2))
        self.bgLayer:addChild(returnGetDescLb)
        returnGetDescLb:setColor(ccc3(101,227,254))
        self.returnGetDescLb=returnGetDescLb

        local acVo=acAnniversary2VoApi:getAcVo()
        local award=FormatItem(acVo.returnGet,nil,true)
        for j=1,#award do
            local icon,iconScale=G_getItemIcon(award[j],56,true,self.layerNum)
            icon:setTouchPriority(-(self.layerNum-1)*20-5)
            icon:setAnchorPoint(ccp(0,0))
            icon:setPosition(ccp(50+(j-1)*65,G_VisibleSizeHeight-850-yPosOffset/2))
            self.bgLayer:addChild(icon)

            local numLabel=GetTTFLabel("x"..award[j].num,18/iconScale)
            numLabel:setAnchorPoint(ccp(1,0))
            numLabel:setPosition(icon:getContentSize().width-10,-5)
            icon:addChild(numLabel,1)
        end

        local function returnGetCallback(tag,object)
            PlayEffect(audioCfg.mouseClick)
            local acVo=acAnniversary2VoApi:getAcVo()
            local function returnGetRewardCallback(fn,data)
                local ret,sData=base:checkServerData(data)
                print_r(sData,"returnGetRewardCallback")
                if ret==true then
                    acVo:updateSpecialData(sData.data.anniversary2)
                    local award={}
                    for k,v in pairs(sData.data.anniversary2.reward) do
                        local obj=FormatItem(v)[1]
                        table.insert(award,obj)
                        G_addPlayerAward(obj.type, obj.key, obj.id,tonumber(obj.num),nil,true)
                    end
                    G_showRewardTip(award,true)
                    self:updateUI2()
                end
            end
            socketHelper:anniversary2_returnreward(returnGetRewardCallback)
        end
        local returnGetBtn=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",returnGetCallback,nil,getlocal("ac_anniversary2_btn_get"),30,88)
        returnGetBtn:setAnchorPoint(ccp(0.5,0))
        returnGetBtn:setScale(0.7)
        local returnGetMenu=CCMenu:createWithItem(returnGetBtn)
        returnGetMenu:setTouchPriority(-(self.layerNum-1)*20-4)
        returnGetMenu:setPosition(ccp(530,G_VisibleSizeHeight-850-yPosOffset/2))
        self.bgLayer:addChild(returnGetMenu)
        self.returnGetBtn=returnGetBtn
    end
    
    self:updateUI()
end

-- function acAnniversary2Tab3:addTextField(text)
--     local yPosOffset = 0
--     if G_isIphone5()==true then
--         yPosOffset=1136-960
--     end

--     local maxLength=75
--     local lastStr
--     --输入框--------------------------------
--     local function touch2(hd,fn,idx)
--         PlayEffect(audioCfg.mouseClick)
--         if self.editBox then
--             self.editBox:setVisible(true)
--             self.editBox:setText(self.textValue)
--         end
--     end
--     local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("acAnni_codeBg.png",CCRect(2,2,16,16),touch2)
--     backSprie:setContentSize(CCSizeMake(270, 40))
--     backSprie:ignoreAnchorPointForPosition(false)
--     backSprie:setAnchorPoint(ccp(0.5,0.5))
--     backSprie:setIsSallow(false)
--     backSprie:setTouchPriority(-(self.layerNum-1)*20-4)
--     backSprie:setPosition(ccp(320, G_VisibleSizeHeight-700-yPosOffset/2))
--     self.bgLayer:addChild(backSprie,2)

--     local textLabel=GetTTFLabelWrap("",25,CCSizeMake(backSprie:getContentSize().width-20,backSprie:getContentSize().height-20),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
--     textLabel:setAnchorPoint(ccp(0,1))
--     textLabel:setPosition(ccp(10,backSprie:getContentSize().height-5))
--     backSprie:addChild(textLabel,2)
--     --textLabel:setColor(G_ColorGreen)

--     self.textValue=textLabel:getString()
--     --self.textValue=""
--     if self.textValue==nil then
--         self.textValue=""
--     end
--     local function tthandler()

--     end
--     local function callBackHandler(fn,eB,str,type)
--         -- if type==0 then  --开始输入
--         --  textLabel:setString(self.textValue)
--         --  textLabel:setColor(G_ColorWhite)
--         -- else
--         if type==1 then  --检测文本内容变化
--             if str==nil then
--                 self.textValue=""
--             else
--                 self.textValue=str
--                 if changeCallback then
--                     local txt=changeCallback(fn,eB,str,type)
--                     if txt then
--                         self.textValue=txt
--                         eB:setText(self.textValue)
--                     end
--                 end
--             end
--             if G_utfstrlen(str or "")>maxLength then
                
--             else
--                 lastStr=str
--             end
--             textLabel:setString(self.textValue)
--         elseif type==2 then --检测文本输入结束
--             eB:setVisible(false)
--             if G_utfstrlen(self.textValue or "")>maxLength or G_utfstrlen(str or "")>maxLength then
--                 self.textValue=lastStr or ""
--                 eB:setText(self.textValue)
--                 textLabel:setString(self.textValue)
--             end
--         end
--     end
    
--     local xScale,yScale=G_getEditLabScale()
--     local size=CCSizeMake(640,50)
--     local xBox=LuaCCScale9Sprite:createWithSpriteFrameName("acAnni_codeBg.png",CCRect(2,2,16,16),tthandler)
--     self.editBox=CCEditBox:createForLua(size,xBox,nil,nil,callBackHandler)
--     self.editBox:setFont(textLabel.getFontName(textLabel),yScale*textLabel.getFontSize(textLabel)/2)
--     self.editBox:setMaxLength(maxLength)
--     self.editBox:setText(self.textValue)
--     self.editBox:setAnchorPoint(ccp(0.5,0.5))
--     self.editBox:setPosition(ccp(320, G_VisibleSizeHeight-700))

--     --self.editBox:setInputFlag(CCEditBox.kEditBoxInputFlagInitialCapsAllCharacters)
--     self.editBox:setInputFlag(CCEditBox.kEditBoxInputFlagInitialCapsSentence)
--     self.editBox:setInputMode(CCEditBox.kEditBoxInputModeSingleLine)

--     self.editBox:setVisible(false)
--     self.bgLayer:addChild(self.editBox,4)
--     ----------------------------------
--     if(text)then
--         self.editBox:setText(text)
--         textLabel:setString(text)
--         self.textValue=text
--     end
-- end

function acAnniversary2Tab3:addTextField(text)
    local yPosOffset = 0
    if G_isIphone5()==true or G_isIphoneX()==true then
        yPosOffset=1136-960
    end
    local function callBackTargetHandler(fn,eB,str)
    end
    local function tthandler()
    end
    local editTargetBox=LuaCCScale9Sprite:createWithSpriteFrameName("acAnni_codeBg.png",CCRect(2,2,16,16),tthandler)
    editTargetBox:setContentSize(CCSizeMake(270, 40))
    editTargetBox:setIsSallow(false)
    editTargetBox:setTouchPriority(-(self.layerNum-1)*20-4)
    editTargetBox:setPosition(ccp(320, G_VisibleSizeHeight-700-yPosOffset/2))
    local targetBoxLabel=GetTTFLabel(text or "",25)
    targetBoxLabel:setAnchorPoint(ccp(0.5,0.5))
    targetBoxLabel:setPosition(ccp(editTargetBox:getContentSize().width*0.5,editTargetBox:getContentSize().height/2))
    local customEditBox=customEditBoxForShip:new()
    local length=20
    customEditBox:init(editTargetBox,targetBoxLabel,"acAnni_codeBg.png",nil,-(self.layerNum-1)*20-4,length,callBackTargetHandler,nil,nil)
    self.bgLayer:addChild(editTargetBox,2)
    self.inputLb=targetBoxLabel
end

function acAnniversary2Tab3:updateUI2()
    local function realSwitchSubTab(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.anniversary2 then
            acAnniversary2VoApi:updata(sData.data.anniversary2)
            self:updateUI()
        end
    end
    socketHelper:anniversary2_refresh(realSwitchSubTab)
end

function acAnniversary2Tab3:updateUI()
    if self==nil or self.bgLayer==nil then
        return
    end
    print("acAnniversary2Tab3........updateUI")
    local vo=acAnniversary2VoApi:getAcVo()
    local payDayNum=vo.lx or 0 --连续充值次数
    local payDayIsDraw=vo.lxr or 0--连续充值领没领取奖励  1 已领取 0 未领取
    local payDrawNum1=vo.sn--单次充值可领奖次数
    local payDrawedNum2=vo.gn--累计充值已经领取次数
    local payDrawNum2=math.max(0,math.floor(vo.gem/vo.rechargeNum[2])-payDrawedNum2)--累计充值可领取次数
    local payTotalNum=vo.gem--累计充值钻石
    local zhaoHuiStr=vo.ic--活跃玩家的邀请码
    local yaoQing_curNum=SizeOfTable(vo.bd)--邀请玩家数量
    local yaoQing_maxNum=vo.callbackGetLimit--邀请玩家奖励上限
    local yaoQing_payCanDrawNum=vo.returncharge--可领取回归玩家充值奖励次数
    local payerType=vo.u--1流失玩家 2活跃玩家
    local photoPic=playerVoApi:getPic()--头像图片
    local lastPayTime=vo.lt
    local isToday=G_isToday(lastPayTime)
    local yaoqing_drawNum=vo.bn--邀请玩家领取了的次数
    local yaoqing_canNum=math.min(yaoQing_maxNum-yaoqing_drawNum,yaoQing_curNum-yaoqing_drawNum)
    local yaoQiing_payMaxNum=vo.callrechargeGetLimit--邀请玩家充值奖励领取上限
    local yaoQing_payDrawNum=vo.rcn
    local yaoqing_payNum_chong=vo.returnRecharge
    local leiji_curNum=payTotalNum-payDrawedNum2*vo.rechargeNum[2]

    if self.leijiLb then
        self.leijiLb:setString(getlocal("ac_anniversary2_charge_reward_sub_desc2",{leiji_curNum,vo.rechargeNum[2]}))
    end

    --领取过，设置领取了3天，按钮变灰色
    local payDayBtnLb=tolua.cast(self.goChargeBtn:getChildByTag(11),"CCLabelTTF")
    if payDayIsDraw==1 then
        payDayNum=3
        self.goChargeBtn:setEnabled(false)
        payDayBtnLb:setString(getlocal("ac_anniversary2_btn_got"))--已经领取
    else
        self.goChargeBtn:setEnabled(true)
        if payDayNum>=3 then
            payDayBtnLb:setString(getlocal("ac_anniversary2_btn_get"))--领取
        else
            payDayBtnLb:setString(getlocal("ac_anniversary2_btn_gocharge"))--去充值
        end
    end
    for i=1,3 do
        self.daySignLbTb[i]:setColor(G_ColorWhite)
        if i<=payDayNum then
            if i==payDayNum and isToday then
                self.daySignLbTb[i]:setColor(ccc3(243,209,92))--当天黄色
            end
            self.daySignTb[i]:setVisible(true)
        else
            self.daySignTb[i]:setVisible(false)
        end
    end

    local payBtnLb1=tolua.cast(self.payBtnTb[1]:getChildByTag(11),"CCLabelTTF")
    local payBtnLb2=tolua.cast(self.payBtnTb[2]:getChildByTag(11),"CCLabelTTF")
    if payDrawNum1>0 then
        payBtnLb1:setString(getlocal("ac_allianceshare_lab4",{payDrawNum1}))
    else
        payBtnLb1:setString(getlocal("ac_anniversary2_btn_gocharge"))
    end
    if payDrawNum2>0 then
        payBtnLb2:setString(getlocal("ac_allianceshare_lab4",{payDrawNum2}))
    else
        payBtnLb2:setString(getlocal("ac_anniversary2_btn_gocharge"))
    end

    if payerType==2 then
        local getBtnLb1=tolua.cast(self.getBtnTb[1]:getChildByTag(11),"CCLabelTTF")
        local getBtnLb2=tolua.cast(self.getBtnTb[2]:getChildByTag(11),"CCLabelTTF")
        if yaoqing_canNum>0 then
            self.getBtnTb[1]:setEnabled(true)
            getBtnLb1:setString(getlocal("ac_allianceshare_lab4",{yaoqing_canNum}))
        else
            self.getBtnTb[1]:setEnabled(false)
        end
        if yaoQing_payCanDrawNum>0 then
            self.getBtnTb[2]:setEnabled(true)
            getBtnLb2:setString(getlocal("ac_allianceshare_lab4",{yaoQing_payCanDrawNum}))
        else
            self.getBtnTb[2]:setEnabled(false)
        end
        self.callLbTb[1]:setString(getlocal("ac_anniversary2_callback_sub_desc1",{yaoQing_curNum,yaoQing_maxNum}))
        self.callLbTb[2]:setString(getlocal("ac_anniversary2_callback_sub_desc2",{yaoqing_payNum_chong,yaoQing_payDrawNum+yaoQing_payCanDrawNum,yaoQiing_payMaxNum}))
    else
        if(vo.bd==nil or next(vo.bd)==nil or vo.bd[1]==nil or next(vo.bd[1])==nil or (vo.bd and vo.bd[1] and vo.bd[1][2] and vo.bd[1][2]==1))then
            self.returnGetBtn:setEnabled(false)

            tolua.cast(self.bindBtn:getChildByTag(99),"CCLabelTTF"):setString(getlocal("ac_anniversary2_btn_callback"))
            self.bindBtn:setEnabled(true)
        else
            self.returnGetBtn:setEnabled(true)

            tolua.cast(self.bindBtn:getChildByTag(99),"CCLabelTTF"):setString(getlocal("ac_anniversary2_btn_binded"))
            self.bindBtn:setEnabled(false)
        end
        
        if(vo.bd and vo.bd[1] and vo.bd[1][2] and vo.bd[1][2]==1)then
            tolua.cast(self.returnGetBtn:getChildByTag(88),"CCLabelTTF"):setString(getlocal("ac_anniversary2_btn_got"))

            tolua.cast(self.bindBtn:getChildByTag(99),"CCLabelTTF"):setString(getlocal("ac_anniversary2_btn_binded"))
            self.bindBtn:setEnabled(false)
        else
            tolua.cast(self.returnGetBtn:getChildByTag(88),"CCLabelTTF"):setString(getlocal("ac_anniversary2_btn_get"))
        end
    end
end

function acAnniversary2Tab3:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end