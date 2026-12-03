acAnniversary2Tab2=commonDialog:new()

function acAnniversary2Tab2:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self
    self.picLb={}
    self.picFrame={}
    self.midLb={}
    self.midIconGray={}
    self.midIcon={}
    self.arrow={}
    self.sendTime=10

    return nc
end 

function acAnniversary2Tab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end
function acAnniversary2Tab2:updateUI()
    if self==nil or self.bgLayer==nil then
        return
    end
    local acVo = acAnniversary2VoApi:getAcVo()
    if acVo ~= nil then
        if activityVoApi:isStart(acVo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
          if self ~= nil then
            self:close()
          end
        elseif self ~= nil and self.tv ~= nil then -- 如果数据发生了改变并且当前板子还打开着，就要刷新板子
          local recordPoint = self.tv:getRecordPoint()
          self.tv:reloadData()
          self.tv:recoverToRecordPoint(recordPoint)
        end
    end

    local acVo=acAnniversary2VoApi:getAcVo()
    self.countLb:setString(acVo.score)

    local blueCardNums={}
    blueCardNums[1]=acVo.anv_b1
    blueCardNums[2]=acVo.anv_b2
    blueCardNums[3]=acVo.anv_b3
    blueCardNums[4]=acVo.anv_b4

    for i=1,#blueCardNums do
        self.picLb[i]:setString("x"..blueCardNums[i])

        if(blueCardNums[i]==0)then
            self.picFrame[i]:setVisible(true)
        else
            self.picFrame[i]:setVisible(false)
        end
    end

    for i=1,5 do
        self.midLb[i]:setString(acVo.gift[i].supportNeed)

        if(acVo.score>=acVo.gift[i].supportNeed)then
            self.midIconGray[i]:setVisible(false)
            self.midIcon[i]:setVisible(true)
            self.midLb[i]:setColor(ccc3(255,255,255))
        else
            self.midIconGray[i]:setVisible(true)
            self.midIcon[i]:setVisible(false)
            self.midLb[i]:setColor(ccc3(165,165,165))
        end

        if(acVo.support[i]==1)then
            self.midIcon[i]:setVisible(false)
            -- self.midIconGray[i]:setVisible(true)
            self.midLb[i]:setColor(ccc3(165,165,165))
        end
    end

    -- for i=2,5 do
    --     if(acVo.score>=acVo.gift[i].supportNeed)then
    --         self.arrow[i-1]:setVisible(true)
    --     else
    --         self.arrow[i-1]:setVisible(false)
    --     end
    -- end

    self.leftBtnLb:setString("x"..acVo.anv_a2)
    self.rightBtnLb:setString("x"..acVo.anv_a1)

    self.leftNumBg:setContentSize(CCSizeMake(self.leftBtnLb:getContentSize().width+5,self.leftBtnLb:getContentSize().height+5))
    self.rightNumBg:setContentSize(CCSizeMake(self.rightBtnLb:getContentSize().width+5,self.rightBtnLb:getContentSize().height+5))
end

function acAnniversary2Tab2:initTableView()
    local yPosOffset = 0
    if G_isIphone5()==true or G_isIphoneX()==true then
        yPosOffset=1136-960
    end

    local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("acAnni_commonBg.png",CCRect(24,24,54,4),function()end)
    backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth-40,145))
    backSprie:setAnchorPoint(ccp(0.5,1))
    backSprie:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight - 205))
    backSprie:setTouchPriority(-(self.layerNum-1)*20-4)
    backSprie:setIsSallow(true)
    self.bgLayer:addChild(backSprie)

    local messageLabel=GetTTFLabelWrap(getlocal("ac_anniversary2_desc1"),18,CCSizeMake(400,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    messageLabel:setAnchorPoint(ccp(0,1))
    messageLabel:setPosition(ccp(150, G_VisibleSizeHeight-230))
    self.bgLayer:addChild(messageLabel)
    messageLabel:setColor(ccc3(255,171,50))

    local desTv,desLabel=G_LabelTableView(CCSizeMake(395,70),getlocal("ac_anniversary2_desc2"),18,kCCTextAlignmentLeft)
    self.bgLayer:addChild(desTv)
    desTv:setPosition(ccp(150,G_VisibleSizeHeight-335))
    -- desTv:setAnchorPoint(ccp(0,1))
    desTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    desTv:setMaxDisToBottomOrTop(100)
    desLabel:setColor(ccc3(254,228,171))

    local function clickBoxHandler()
    end
    local boxSp=LuaCCSprite:createWithSpriteFrameName("acAnni_cards.png",clickBoxHandler)
    boxSp:setTouchPriority(-(self.layerNum-1)*20-2)
    boxSp:setPosition(92,G_VisibleSizeHeight-280)
    self.bgLayer:addChild(boxSp)
    -- boxSp:setScale(0.6)

    -- local function touch(tag,object)
    --     PlayEffect(audioCfg.mouseClick)
    --     local tabStr={}
    --     if base.harmonyversion==1 then
    --       local rewardData = G_getShenHeAward(acJjhdVoApi.name)
    --       local reward = FormatItem(rewardData)[1]
    --       tabStr={" ",getlocal("sh_ac_jjhd_notice7")," ",getlocal("sh_ac_jjhd_notice6")," ",getlocal("sh_ac_jjhd_notice5")," ",getlocal("sh_ac_jjhd_notice4")," ",getlocal("sh_ac_jjhd_notice3")," ",getlocal("sh_ac_jjhd_notice2",{reward.name})," ",getlocal("sh_ac_jjhd_notice1",{reward.name})," "}
    --     else
    --       tabStr={" ",getlocal("ac_jjhd_notice6")," ",getlocal("ac_jjhd_notice5")," ",getlocal("ac_jjhd_notice4")," ",getlocal("ac_jjhd_notice3")," ",getlocal("ac_jjhd_notice2")," ",getlocal("ac_jjhd_notice1")," "}
    --     end
    --     local tabColor={nil, nil, nil, nil, nil,nil, nil,nil,nil}      
    --     local td=smallDialog:new()
    --     local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,20,tabColor,nil,nil,true)
    --     sceneGame:addChild(dialog,self.layerNum+1)
    -- end
    -- local menuItemDesc=GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",touch,nil,nil,0)
    -- menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
    -- -- menuItemDesc:setScale(0.8)
    -- local menuDesc=CCMenu:createWithItem(menuItemDesc)
    -- menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    -- menuDesc:setPosition(ccp(G_VisibleSizeWidth-65,G_VisibleSizeHeight-255))
    -- self.bgLayer:addChild(menuDesc)

    local midBg=CCSprite:createWithSpriteFrameName("acAnni_tab2MidBg.png")
    midBg:setPosition(96,G_VisibleSizeHeight-410-yPosOffset/3)
    self.bgLayer:addChild(midBg)

    local countNameLb=GetTTFLabelWrap(getlocal("ac_anniversary2_count"),18,CCSizeMake(120,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    countNameLb:setAnchorPoint(ccp(0.5,0.5))
    countNameLb:setPosition(ccp(95, G_VisibleSizeHeight-400-yPosOffset/3))
    self.bgLayer:addChild(countNameLb)
    countNameLb:setColor(ccc3(255,255,255))

    local countLb=GetTTFLabel(0,18)
    countLb:setAnchorPoint(ccp(0.5,0.5))
    countLb:setPosition(ccp(95, G_VisibleSizeHeight-425-yPosOffset/3))
    self.bgLayer:addChild(countLb)
    countLb:setColor(ccc3(103,237,113))
    self.countLb=countLb

    local function boxClickHandler(object,name,tag)  
        local acVo = acAnniversary2VoApi:getAcVo()
        local function getBoxReward()
            local function sprewardRewardCallback(fn,data)
                local ret,sData=base:checkServerData(data)
                print_r(sData,"getBoxReward")
                if ret==true then
                    local award={}
                    for k,v in pairs(sData.data.anniversary2.reward) do
                        local obj=FormatItem(v)[1]
                        table.insert(award,obj)
                        G_addPlayerAward(obj.type, obj.key, obj.id,tonumber(obj.num),nil,true)
                    end
                    G_showRewardTip(award,true)
                    acVo:updateSpecialData(sData.data.anniversary2)
                    self:updateUI()
                end
            end
            socketHelper:anniversary2_spreward(tag-1000,sprewardRewardCallback) 
        end
        
        local idx=tag-1000
        if(acVo.score>=acVo.gift[idx].supportNeed and acVo.support[idx]==0)then
            G_showReward(acVo.gift[tag-1000].gift,self.layerNum+1,CCSizeMake(600,550),_,getlocal("ac_anniversary2_support_reward_title"),getlocal("ac_anniversary2_support_reward_desc",{acVo.gift[idx].supportNeed}),getlocal("ac_Gqlh_reward_title"),getBoxReward)
        else
            G_showReward(acVo.gift[tag-1000].gift,self.layerNum+1,CCSizeMake(600,550),_,getlocal("ac_anniversary2_support_award"),getlocal("ac_anniversary2_support_reward_desc",{acVo.gift[idx].supportNeed}))
        end
    end

    local midPos={{172,G_VisibleSizeHeight-385-yPosOffset/3},{265,G_VisibleSizeHeight-425-yPosOffset/3},{355,G_VisibleSizeHeight-385-yPosOffset/3},{445,G_VisibleSizeHeight-425-yPosOffset/3},{537,G_VisibleSizeHeight-385-yPosOffset/3}}
    for i=1,5 do
        local midIconBg=LuaCCSprite:createWithSpriteFrameName("acAnni_midIcon1.png",boxClickHandler)
        midIconBg:setTag(1000+i)
        midIconBg:setTouchPriority(-(self.layerNum-1)*20-5)
        midIconBg:setPosition(midPos[i][1],midPos[i][2])
        self.bgLayer:addChild(midIconBg)

        local midIcon=CCSprite:createWithSpriteFrameName("acAnni_midIcon2.png")
        midIcon:setPosition(midPos[i][1],midPos[i][2])
        self.bgLayer:addChild(midIcon)
        self.midIcon[i]=midIcon

        local midIconGray=GraySprite:createWithSpriteFrameName("acAnni_midIcon1.png")
        midIconGray:setPosition(midPos[i][1],midPos[i][2])
        self.bgLayer:addChild(midIconGray)
        midIconGray:setVisible(false)
        self.midIconGray[i]=midIconGray

        local midLb=GetTTFLabel(0,20)
        midLb:setAnchorPoint(ccp(0.5,0.5))
        midLb:setPosition(ccp(midPos[i][1],midPos[i][2]-35))
        self.bgLayer:addChild(midLb)
        midLb:setColor(ccc3(165,165,165))
        self.midLb[i]=midLb

        if(i==1 or i==3)then
            local arrowb=CCSprite:createWithSpriteFrameName("acAnni_arrowDownb.png")
            arrowb:setPosition(midPos[i][1]+43,midPos[i][2]-35)
            self.bgLayer:addChild(arrowb)

            local arrow=CCSprite:createWithSpriteFrameName("acAnni_arrowDown.png")
            arrow:setPosition(midPos[i][1]+43,midPos[i][2]-35)
            self.bgLayer:addChild(arrow)
            self.arrow[i]=arrow
        elseif(i==2 or i==4)then
            local arrowb=CCSprite:createWithSpriteFrameName("acAnni_arrowUpb.png")
            arrowb:setPosition(midPos[i][1]+43,midPos[i][2]+35)
            self.bgLayer:addChild(arrowb)

            local arrow=CCSprite:createWithSpriteFrameName("acAnni_arrowUp.png")
            arrow:setPosition(midPos[i][1]+43,midPos[i][2]+35)
            self.bgLayer:addChild(arrow)
            self.arrow[i]=arrow
        end
        
    end

    local anchorPointPic={{1,0},{0,0},{1,1},{0,1}}
    local anchorPointLb={{0,0},{1,0},{0,0},{1,0}}
    local posLb={{72,G_VisibleSizeHeight-657-yPosOffset/3+30},{570,G_VisibleSizeHeight-657-yPosOffset/3+30},{72,G_VisibleSizeHeight-800-yPosOffset/3+30},{570,G_VisibleSizeHeight-800-yPosOffset/3+30}}
    local xOffsets={-5,5,-5,5}
    for i=1,4 do
        -- local pic=LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(20,20,10,10),function()end)
        local pic=CCSprite:createWithSpriteFrameName("acAnni_card"..i..".png")
        -- pic:setContentSize(CCSizeMake(260,150))
        pic:setAnchorPoint(ccp(anchorPointPic[i][1],anchorPointPic[i][2]))
        pic:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight - 665-yPosOffset/3+30))
        self.bgLayer:addChild(pic)

        local picFrame=LuaCCScale9Sprite:createWithSpriteFrameName("acAnni_cardFrame.png",CCRect(1,1,8,8),function()end)
        -- local picFrame=CCSprite:createWithSpriteFrameName("acAnni_card"..i..".png")
        picFrame:setContentSize(CCSizeMake(260,150))
        picFrame:setAnchorPoint(ccp(anchorPointPic[i][1],anchorPointPic[i][2]))
        picFrame:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight - 665-yPosOffset/3+30))
        self.bgLayer:addChild(picFrame)
        self.picFrame[i]=picFrame

        local picLbBg=LuaCCScale9Sprite:createWithSpriteFrameName("acAnni_cardFrame.png",CCRect(1,1,8,8),function()end)
        picLbBg:setAnchorPoint(ccp(anchorPointLb[i][1],anchorPointLb[i][2]))
        picLbBg:setPosition(ccp(posLb[i][1]+xOffsets[i],posLb[i][2]))
        self.bgLayer:addChild(picLbBg)
        picLbBg:setContentSize(CCSizeMake(50,20))

        local picLb=GetTTFLabel("x0",20)
        picLb:setAnchorPoint(ccp(anchorPointLb[i][1],anchorPointLb[i][2]))
        picLb:setPosition(ccp(posLb[i][1],posLb[i][2]))
        self.bgLayer:addChild(picLb)
        self.picLb[i]=picLb
    end

    local function calling()
        PlayEffect(audioCfg.mouseClick)
        local acVo=acAnniversary2VoApi:getAcVo()
        if(acVo.anv_b1>0 and acVo.anv_b2>0 and acVo.anv_b3>0 and acVo.anv_b4>0)then
        else
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_anniversary2_lack_pic1"),30)
            return 
        end
        local function callRewardCallback(fn,data)
            local ret,sData=base:checkServerData(data)
            print_r(sData,"callRewardCallback")
            if ret==true then
                acVo:updateSpecialData(sData.data.anniversary2)
                local award={}
                for k,v in pairs(sData.data.anniversary2.reward) do
                    local obj=FormatItem(v)[1]
                    table.insert(award,obj)
                    G_addPlayerAward(obj.type, obj.key, obj.id,tonumber(obj.num),nil,true)
                end
                G_showRewardTip(award,true)
                self:updateUI()
            end
        end
        socketHelper:anniversary2_support(callRewardCallback)
    end
    local callBtn=GetButtonItem("acAnni_midBtn1.png","acAnni_midBtn2.png","acAnni_midBtn2.png",calling,nil,getlocal("ac_anniversary2_mid_btn_text"),24,nil,10)
    callBtn:setAnchorPoint(ccp(0.5,0.5))
    local callMenu=CCMenu:createWithItem(callBtn)
    callMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    callMenu:setPosition(ccp(322,G_VisibleSizeHeight-665-yPosOffset/3+30))
    self.bgLayer:addChild(callMenu)

    local noticeLb=GetTTFLabelWrap(getlocal("ac_anniversary2_notice"),18,CCSizeMake(530,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    noticeLb:setAnchorPoint(ccp(0.5,0.5))
    noticeLb:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-805-yPosOffset/3))
    self.bgLayer:addChild(noticeLb)

    local function leftCallback(tag,object)
        local acVo=acAnniversary2VoApi:getAcVo()
        if(acVo.anv_a2>0)then
        else
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_anniversary2_lack_pic"),30)
            return 
        end

        PlayEffect(audioCfg.mouseClick)
        local function redCardShareCallback(fn,data)
            local ret,sData=base:checkServerData(data)
            local acVo=acAnniversary2VoApi:getAcVo()
            print_r(sData,"redCardShareCallback")
            if ret==true then
                self.sendTime=0
                acVo:updateSpecialData(sData.data.anniversary2)
                self:updateUI()
                
                print_r(sData.data.cardinfo)
                local vo=acAnniversary2VoApi:getAcVo()
                local info=sData.data.cardinfo
                local nu=info.nu
                local sendStr=getlocal("ac_anniversary2_share_card",{playerVoApi:getPlayerName()})
                local params=playerVoApi:getPlayerDataForChatMsg(3,2,sendStr)
                params.anniversary2share=info.sender
                params.anniversary2shareTs=vo.et
                params.sendStr=sendStr
                params.playerId=info.sender
                params.id=info.id
                params.nu=nu
                local aid=playerVoApi:getPlayerAid()
                if aid~=0 then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("shareSuccess"),30)
                    chatVoApi:sendChatMessage(aid+1,playerVoApi:getUid(),playerVoApi:getPlayerName(),0,sendStr,params)
                end
            end
        end

        --5秒限制
        if self.sendTime<5 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_sgshape_five_error"),30)
        else
            socketHelper:anniversary2_share(redCardShareCallback)
        end
    end
    local lsize=25
    local addh=0
    if G_isLongLanguage() then
        lsize=18
        addh=10
    end
    local leftBtn=GetButtonItem("acAnni_cardRed.png","acAnni_cardRed.png","acAnni_cardRed.png",leftCallback,6,getlocal("ac_anniversary2_btn_share"),lsize,7,10)
    leftBtn:setAnchorPoint(ccp(0.5,0.5))
    local leftMenu=CCMenu:createWithItem(leftBtn)
    leftMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    leftMenu:setPosition(ccp(175,G_VisibleSizeHeight-860-yPosOffset/2))
    self.bgLayer:addChild(leftMenu)

    local leftBtnTextLb = tolua.cast(leftBtn:getChildByTag(7),"CCLabelTTF")
    leftBtnTextLb:setPositionY(leftBtnTextLb:getPositionY()-50-addh)
    local lbSc=1
    if G_isLongLanguage() then
        lbSc=0.8
    end
    leftBtnTextLb:setScale(lbSc)
    if G_getCurChoseLanguage()=="ru" then
        leftBtnTextLb:setFontSize(20)
    end

    local leftNumBg=LuaCCScale9Sprite:createWithSpriteFrameName("acAnni_numBg.png",CCRect(3,3,14,13),function()end)
    leftNumBg:setAnchorPoint(ccp(1,0.5))
    leftNumBg:setPosition(ccp(230, G_VisibleSizeHeight-860-20-yPosOffset/2))
    self.bgLayer:addChild(leftNumBg)
    self.leftNumBg=leftNumBg

    local leftBtnLb=GetTTFLabel("x0",20)
    leftBtnLb:setAnchorPoint(ccp(1,0.5))
    leftBtnLb:setPosition(ccp(230-2, G_VisibleSizeHeight-860-20-yPosOffset/2))
    self.bgLayer:addChild(leftBtnLb)
    leftBtnLb:setColor(ccc3(255,255,255))
    self.leftBtnLb=leftBtnLb

    local function rightCallback(tag,object)
        PlayEffect(audioCfg.mouseClick)
        local acVo=acAnniversary2VoApi:getAcVo()
        if(acVo.anv_a1>0)then
        else
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_anniversary2_lack_pic"),30)
            return 
        end
        local function blueCardRewardCallback(fn,data)
            local ret,sData=base:checkServerData(data)
            print_r(sData,"blueCardRewardCallback")
            if ret==true then
                acVo:updateSpecialData(sData.data.anniversary2)
                local award={}
                for k,v in pairs(sData.data.anniversary2.reward) do
                    print_r(v,k)
                    local obj=FormatItem(v)[1]
                    table.insert(award,obj)
                    G_addPlayerAward(obj.type, obj.key, obj.id,tonumber(obj.num),nil,true)
                end
                G_showRewardTip(award,true)
                self:updateUI()
            end
        end
        socketHelper:anniversary2_usebluecard(blueCardRewardCallback)
    end
    local rightBtn=GetButtonItem("acAnni_cardBlue.png","acAnni_cardBlue.png","acAnni_cardBlue.png",rightCallback,8,getlocal("ac_anniversary2_btn_open"),24,9,10)
    rightBtn:setAnchorPoint(ccp(0.5,0.5))
    local rightMenu=CCMenu:createWithItem(rightBtn)
    rightMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    rightMenu:setPosition(ccp(475,G_VisibleSizeHeight-860-yPosOffset/2))
    self.bgLayer:addChild(rightMenu)

    local rightBtnTextLb = tolua.cast(rightBtn:getChildByTag(9),"CCLabelTTF")
    rightBtnTextLb:setPositionY(rightBtnTextLb:getPositionY()-50)

    local rightNumBg=LuaCCScale9Sprite:createWithSpriteFrameName("acAnni_numBg.png",CCRect(3,3,14,13),function()end)
    rightNumBg:setAnchorPoint(ccp(1,0.5))
    rightNumBg:setPosition(ccp(530, G_VisibleSizeHeight-860-20-yPosOffset/2))
    self.bgLayer:addChild(rightNumBg)
    self.rightNumBg=rightNumBg

    local rightBtnLb=GetTTFLabel("x0",20)
    rightBtnLb:setAnchorPoint(ccp(1,0.5))
    rightBtnLb:setPosition(ccp(530-2, G_VisibleSizeHeight-860-20-yPosOffset/2))
    self.bgLayer:addChild(rightBtnLb)
    rightBtnLb:setColor(ccc3(255,255,255))
    self.rightBtnLb=rightBtnLb

    self:updateUI()
end

function acAnniversary2Tab2:tick()
    self.sendTime=self.sendTime+1
end

function acAnniversary2Tab2:dispose()
    self.picLb={}
    self.picFrame={}
    self.midLb={}
    self.midIconGray={}
    self.midIcon={}
    self.arrow={}

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end