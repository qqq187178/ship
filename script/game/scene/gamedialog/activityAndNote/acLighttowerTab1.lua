acLighttowerTab1=commonDialog:new()

function acLighttowerTab1:new()
	local nc={}
    setmetatable(nc, self)
	self.__index=self
	return nc
end	

function acLighttowerTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self.guangSpTb={}
    self.guangLbTb={}
    self.taSpTb={}
    self.iconBtnTb={}
    self.cellBkgTb={}

    self:initView()
    return self.bgLayer
end

function acLighttowerTab1:initView()
    self.posY=G_VisibleSizeHeight - 160
    self:initInfo()
    self:initMid()

    self:updateUI()
end

function acLighttowerTab1:initInfo()
    local addH=5
    local titleW = G_VisibleSizeWidth-40
    local titileH = 150
    local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(10, 10, 1, 1),function()end)
    backSprie:setAnchorPoint(ccp(0,1))
    backSprie:setContentSize(CCSizeMake(titleW, titileH))
    backSprie:setPosition(ccp(20, self.posY))
    self.bgLayer:addChild(backSprie,2)

    self.posY=backSprie:getPositionY()-backSprie:getContentSize().height-addH

    local timeTime = GetTTFLabel(getlocal("activity_timeLabel"),24)
    timeTime:setAnchorPoint(ccp(0.5,1))
    timeTime:setColor(G_ColorYellowPro)
    timeTime:setPosition(ccp(titleW*0.5, titileH -10))
    backSprie:addChild(timeTime,3)
    local vo = acLighttowerVoApi:getAcVo()
    if vo then
      local timeStr=activityVoApi:getActivityTimeStr(vo.st,vo.acEt)
      local timeLb=GetTTFLabel(timeStr,24)
      timeLb:setAnchorPoint(ccp(0.5,1))
      timeLb:setPosition(timeTime:getPositionX(), titileH - 35)
      backSprie:addChild(timeLb,3)
      timeLb:setColor(G_ColorYellow)
    end

    local desLabel = G_LabelTableView(CCSizeMake(titleW-20,80),getlocal("ac_lighttower_tab1_desc"),25,kCCTextAlignmentLeft)
    desLabel:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    desLabel:setMaxDisToBottomOrTop(70)
    desLabel:setAnchorPoint(ccp(0,0))
    desLabel:setPosition(ccp(10, 5))
    backSprie:addChild(desLabel,5)

    local function touch(tag,object)
        local sd=smallDialog:new()
        local tabStr={"",getlocal("ac_lighttower_tab1_info6"),"\n",getlocal("ac_lighttower_tab1_info5"),"\n",getlocal("ac_lighttower_tab1_info4"),"\n",getlocal("ac_lighttower_tab1_info3"),"\n",getlocal("ac_lighttower_tab1_info2"),"\n",getlocal("ac_lighttower_tab1_info1")}
        local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,nil,nil,nil,true)
        sceneGame:addChild(dialogLayer,self.layerNum+1)
        dialogLayer:setPosition(ccp(0,0))
    end
    local menuItemDesc=GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",touch,nil,nil,0)
    menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(ccp(titleW - 50, titileH - 35))
    backSprie:addChild(menuDesc,1)
end

function acLighttowerTab1:initMid()
    local vo = acLighttowerVoApi:getAcVo()
    local allServerRewardTb=vo.allReward
    local allLen=SizeOfTable(allServerRewardTb)
    local pRewarTb=vo.specialReward

    local function showAward(idx)
        local vo = acLighttowerVoApi:getAcVo()
        if idx<=allLen then
            local curNum=acLighttowerVoApi:getAllNumTb()[idx]
            if curNum>=allServerRewardTb[idx][1] and vo.taInfoTb[idx]==0 then
                local function realSwitchSubTab(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true and sData.data.lighttower then
                        acLighttowerVoApi:updata(sData.data.lighttower)
                        self:updateUI()
                        local award = FormatItem(sData.data.reward,true)
                        G_showRewardTip(award,true)
                        for k,v in pairs(award) do
                            G_addPlayerAward(v.type, v.key, v.id,tonumber(v.num),nil,true)
                        end
                    end
                end
                socketHelper:getLighttowerLayerreward(idx,realSwitchSubTab)
            else
                --阶段奖励展示
                G_showReward(allServerRewardTb[idx][2],self.layerNum,CCSizeMake(600,500),true)
            end
        elseif idx==10 then
            --个人奖励展示
            require "luascript/script/game/scene/gamedialog/activityAndNote/acLighttowerHistoryDialog"
            local sd=acLighttowerHistoryDialog:new(self.layerNum + 1)
            local dialog= sd:init(nil)
        elseif idx==11 then
            -- 终极大奖
            local function callFun()
                local function realSwitchSubTab(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true and sData.data.lighttower then
                        acLighttowerVoApi:updata(sData.data.lighttower)
                        self:updateUI()
                        local award = FormatItem(sData.data.reward,true)
                        G_showRewardTip(award,true)
                        for k,v in pairs(award) do
                            G_addPlayerAward(v.type, v.key, v.id,tonumber(v.num),nil,true)
                        end
                    end
                end
                socketHelper:getLighttowerFinalgift(realSwitchSubTab)
            end
            local acArr = CCArray:create()
            local callBackFun = CCCallFunc:create(callFun)
            local delayTime = CCDelayTime:create(0.5)
            acArr:addObject(delayTime)
            acArr:addObject(callBackFun)
            local seq = CCSequence:create(acArr)
            self.bgLayer:runAction(seq)
            self.awardBtn:setEnabled(false)
            self:playSmokeParticles(sceneGame)
        elseif idx==12 then
            --自动完成
            local function callFun()
                local function realSwitchSubTab(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true and sData.data.lighttower then
                        acLighttowerVoApi:updata(sData.data.lighttower)
                        self:updateUI()

                        local diffGems = playerVoApi:getGems()-vo.tkInfo.gem
                        playerVoApi:setValue("gems",diffGems)
                    end
                end
                local function gotoPayHandler()
                    vipVoApi:showRechargeDialog(self.layerNum+1)
                end
                local function buyHandler()
                    socketHelper:getLighttowerUsegem(vo.tkInfo.id,realSwitchSubTab)
                end
                if playerVoApi:getGems() < vo.tkInfo.gem then
                    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),gotoPayHandler,getlocal("dialog_title_prompt"),getlocal("alliance_createAllianceNoGem"),nil,self.layerNum+1,nil,nil,gotoPayHandler,getlocal("confirm"),getlocal("activity_heartOfIron_goto"))
                else
                    buyHandler()
                end
            end
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),callFun,getlocal("dialog_title_prompt"),getlocal("ac_lighttower_tab1_autoTips",{vo.tkInfo.gem}),nil,self.layerNum+1,nil,nil)
        elseif idx==13 then
            --去完成
            G_goToDialog(vo.tkInfo.ty,self.layerNum+1,true)
        elseif idx==14 then
            local function callFun()
                --领取任务奖励
                local function realSwitchSubTab(fn,data)
                    self.gotoBtn2:setEnabled(true)
                    local ret,sData=base:checkServerData(data)
                    if ret==true and sData.data.lighttower then
                        acLighttowerVoApi:updata(sData.data.lighttower)
                        self:updateUI()
                        local award = FormatItem(sData.data.reward,true)
                        G_showRewardTip(award,true)
                        for k,v in pairs(award) do
                            G_addPlayerAward(v.type, v.key, v.id,tonumber(v.num),nil,true)
                        end
                    else
                        self.gotoBtn2:setEnabled(true)
                    end
                end
                socketHelper:getLighttowerTaskreward(vo.tkInfo.id, realSwitchSubTab)
            end
            local acArr = CCArray:create()
            local callBackFun = CCCallFunc:create(callFun)
            local delayTime = CCDelayTime:create(0.5)
            acArr:addObject(delayTime)
            acArr:addObject(callBackFun)
            local seq = CCSequence:create(acArr)
            self.bgLayer:runAction(seq)

            self:playFlyEff()
            self.gotoBtn2:setEnabled(false)
        end
        
    end

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local bkgSp = CCSprite:create("public/acLighttower_bkg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    bkgSp:setAnchorPoint(ccp(0.5,1))
    bkgSp:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight-160))
    self.bgLayer:addChild(bkgSp)
    self.bkgSp=bkgSp

    local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("acLighttower_big_bkg.png",CCRect(5, 5, 1, 1),function () end)
    backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth-40,G_VisibleSizeHeight-160-bkgSp:getContentSize().height))
    backSprie:setAnchorPoint(ccp(0.5,0))
    backSprie:setPosition(ccp(G_VisibleSizeWidth*0.5,35))
    self.bgLayer:addChild(backSprie)

    local colorTb={ccc3(169,163,132),ccc3(93,163,91),ccc3(70,120,183),ccc3(153,54,230),ccc3(169,85,150),ccc3(220,143,33)}
    for k,v in pairs(allServerRewardTb) do
        local scale=0.3
        if k==allLen then
            scale=0.4
        end
        local sy=bkgSp:getContentSize().height-200-(allLen-k)*50
        local cellBkg = LuaCCScale9Sprite:createWithSpriteFrameName("acLighttower_arrow.png",CCRect(10, 10, 1, 1),function()end)
        cellBkg:setContentSize(CCSizeMake(250, 28))
        cellBkg:setAnchorPoint(ccp(0,0))
        cellBkg:setPosition(ccp(10,sy))
        bkgSp:addChild(cellBkg,6)
        self.cellBkgTb[k]=cellBkg

        local guangSp = CCSprite:createWithSpriteFrameName("AperturePhoto.png")
        guangSp:setAnchorPoint(ccp(0.5,0.5))
        guangSp:setPosition(ccp(20,20))
        guangSp:setScale(scale)
        cellBkg:addChild(guangSp)
        self.guangSpTb[k]=guangSp

        local iconBtn=GetButtonItem("giftBox.png","giftBox.png","giftBox.png",showAward,k,"",25,11)
        iconBtn:setAnchorPoint(ccp(0.5,0.5))
        iconBtn:setScale(scale)
        local iconMenu=CCMenu:createWithItem(iconBtn)
        iconMenu:setTouchPriority(-(self.layerNum-1)*20-3)
        iconMenu:setPosition(ccp(20,20))
        cellBkg:addChild(iconMenu,2)
        self.iconBtnTb[k]=iconBtn

        local lb = GetTTFLabelWrap("100/1000",25,CCSizeMake(160,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        lb:setAnchorPoint(ccp(0,0.5))
        lb:setColor(colorTb[k])
        lb:setPosition(ccp(60,cellBkg:getContentSize().height*0.5))
        cellBkg:addChild(lb)
        self.guangLbTb[k]=lb

        local cSp = CCSprite:createWithSpriteFrameName("acLighttower_ta"..k..".png")
        cSp:setAnchorPoint(ccp(0.5,1))
        cSp:setPosition(ccp(295,bkgSp:getContentSize().height-139))
        bkgSp:addChild(cSp,3)
        self.taSpTb[k]=cSp
        local preTaSp=self.taSpTb[k-1]
        if preTaSp then
            cSp:setPosition(ccp(295+k*0.5,preTaSp:getPositionY()-preTaSp:getContentSize().height+1))
        end
    end

    local size=25
    if G_isLongLanguage() then
        size=20
    end

    local allLb = GetTTFLabel(getlocal("ac_lighttower_tab1_allServer",{}),size,CCSizeMake(300,0),kCCTextAlignmentRight,kCCVerticalTextAlignmentCenter)
    allLb:setAnchorPoint(ccp(1,1))
    allLb:setColor(G_ColorYellowPro)
    allLb:setPosition(ccp(G_VisibleSizeWidth-30,G_VisibleSizeHeight-320))
    self.bgLayer:addChild(allLb,3)
    self.allLb=allLb

    local priLb = GetTTFLabelWrap(getlocal("ac_lighttower_tab1_persion",{}),size,CCSizeMake(300,0),kCCTextAlignmentRight,kCCVerticalTextAlignmentCenter)
    priLb:setAnchorPoint(ccp(1,1))
    priLb:setColor(G_ColorYellowPro)
    priLb:setPosition(ccp(G_VisibleSizeWidth-30,allLb:getPositionY()-allLb:getContentSize().height-5))
    self.bgLayer:addChild(priLb,3)
    self.priLb=priLb

    local autoBtn =GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",showAward,12,getlocal("ac_lighttower_tab1_btn1"),22)
    autoBtn:setAnchorPoint(ccp(0.5,0))
    autoBtnMenu=CCMenu:createWithItem(autoBtn)
    autoBtnMenu:setPosition(ccp(self.bgLayer:getContentSize().width*0.25,35))
    autoBtnMenu:setTouchPriority(-(self.layerNum-1)*20-3)
    self.bgLayer:addChild(autoBtnMenu,3)
    self.autoBtn=autoBtn

    local costLb=GetTTFLabel(100,25)
    costLb:setAnchorPoint(ccp(0,0))
    costLb:setColor(G_ColorYellowPro)
    costLb:setPosition(ccp(50,autoBtn:getContentSize().height-2))
    autoBtn:addChild(costLb)
    self.costLb=costLb
    local gemsSp=CCSprite:createWithSpriteFrameName("IconGold.png")
    gemsSp:setAnchorPoint(ccp(0,0))
    gemsSp:setPosition(ccp(costLb:getPositionX()+costLb:getContentSize().width+5,costLb:getPositionY()))
    autoBtn:addChild(gemsSp)

    local gotoBtn =GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",showAward,13,getlocal("ac_lighttower_tab1_btn2"),25)
    gotoBtn:setAnchorPoint(ccp(0.5,0))
    gotoBtnMenu=CCMenu:createWithItem(gotoBtn)
    gotoBtnMenu:setPosition(ccp(self.bgLayer:getContentSize().width*0.75,35))
    gotoBtnMenu:setTouchPriority(-(self.layerNum-1)*20-3)
    self.bgLayer:addChild(gotoBtnMenu,3) 
    self.gotoBtn=gotoBtn

    local gotoBtn2 =GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",showAward,14,getlocal("superEquipLimit_tab1_drawBtn"),25)
    gotoBtn2:setAnchorPoint(ccp(0.5,0))
    gotoBtn2Menu=CCMenu:createWithItem(gotoBtn2)
    gotoBtn2Menu:setPosition(ccp(self.bgLayer:getContentSize().width*0.75,35))
    gotoBtn2Menu:setTouchPriority(-(self.layerNum-1)*20-3)
    self.bgLayer:addChild(gotoBtn2Menu,3) 
    self.gotoBtn2=gotoBtn2

    local awardBtn=GetButtonItem("acLighttower_btn.png","acLighttower_btn.png","acLighttower_btn.png",showAward,11,getlocal("ac_lighttower_tab1_btn3"),G_getLS(25,18),11)
    awardBtn:setAnchorPoint(ccp(0.5,0))
    local awardMenu=CCMenu:createWithItem(awardBtn)
    awardMenu:setTouchPriority(-(self.layerNum-1)*20-3)
    awardMenu:setPosition(ccp(G_VisibleSizeWidth*0.5,135+123))
    self.bgLayer:addChild(awardMenu,5)
    self.awardBtn=awardBtn

    local showAwardBtn=GetButtonItem("giftBox.png","giftBox.png","giftBox.png",showAward,10,"",25,11)
    showAwardBtn:setAnchorPoint(ccp(1,0))
    local showAwardBtnMenu=CCMenu:createWithItem(showAwardBtn)
    showAwardBtnMenu:setTouchPriority(-(self.layerNum-1)*20-3)
    showAwardBtnMenu:setPosition(ccp(G_VisibleSizeWidth-50,135+123+35))
    self.bgLayer:addChild(showAwardBtnMenu,3)
    showAwardBtn:setScale(0.8)

    G_addWrapLb(self.bgLayer, ccp(showAwardBtnMenu:getPositionX()-showAwardBtn:getContentSize().width*0.5*0.8, showAwardBtnMenu:getPositionY()), getlocal("super_weapon_challenge_reward_preview"), size, showAwardBtn:getContentSize().width*0.8, {anchorCcp=ccp(0.5, 1), childNum=4, lbType="center"})

end

function acLighttowerTab1:playFlyEff()
    local curPos,endPos=self:getFlyPos()
    local dengStr=self:getDengStr()
    local flySp = CCSprite:createWithSpriteFrameName(dengStr)
    flySp:setAnchorPoint(ccp(0,0))
    flySp:setScale(0.7)
    flySp:setPosition(ccp(curPos.x,curPos.y))
    self.bgLayer:addChild(flySp,10)

    local function callFun()
        if flySp then
            flySp:stopAllActions()
            flySp:removeFromParentAndCleanup(true)
            flySp=nil
        end
    end
    local acCallFunc = CCCallFunc:create(callFun)
    local moveTo=CCMoveTo:create(0.5,endPos)
    local scaleToSmall =  CCScaleTo:create(0.5,0.2)
    local acArr=CCArray:create()
    acArr:addObject(moveTo)
    acArr:addObject(acCallFunc)
    local seq=CCSequence:create(acArr)
    flySp:runAction(seq)

    local acArr2=CCArray:create()
    acArr2:addObject(scaleToSmall)
    local seq2=CCSequence:create(acArr2)
    flySp:runAction(seq2)
end

function acLighttowerTab1:getFlyPos()
    local vo=acLighttowerVoApi:getAcVo()
    local type=vo.tkInfo.l or 1
    local target=self.cellBkgTb[type]
    local endx=target:getPositionX()+target:getContentSize().width*0.5
    local endy=target:getPositionY()+target:getContentSize().height*0.5+self.bkgSp:getPositionY()-self.bkgSp:getContentSize().height
    local targetStartPos=ccp(self.flyPosSp:getPositionX()+30,self.flyPosSp:getPositionY()+135)
    local targetEndPos=ccp(endx,endy)
    return targetStartPos,targetEndPos
end

function acLighttowerTab1:getDengStr()
    local vo=acLighttowerVoApi:getAcVo()
    local type=vo.tkInfo.l or 1
    local dengStr="acLighttower_deng_"..type..".png"
    return dengStr
end

function acLighttowerTab1:updateUI()
    print("updateUI")
    local vo = acLighttowerVoApi:getAcVo()
    local allServerRewardTb=vo.allReward
    local allLen=SizeOfTable(allServerRewardTb)
    local pRewarTb=vo.specialReward

    for k,v in pairs(allServerRewardTb) do
        local curN=acLighttowerVoApi:getAllNumTb()[k]
        self.guangLbTb[k]:setString(curN.."/"..v[1])
        if vo.taInfoTb[k]==0 then
            if curN>=v[1] then
                self.guangSpTb[k]:setVisible(true)
                self.taSpTb[allLen-k+1]:setVisible(true)
            else
                self.guangSpTb[k]:setVisible(false)
                self.taSpTb[allLen-k+1]:setVisible(false)
            end
            self.iconBtnTb[k]:setEnabled(true)
        else
            self.guangSpTb[k]:setVisible(false)
            self.taSpTb[allLen-k+1]:setVisible(true)
            self.iconBtnTb[k]:setEnabled(false)
        end
        
    end
    if vo.allServerNum>=vo.totalAtt and vo.taInfoTb[allLen+1]==0 and vo.perNum>=vo.specialReward[1][1] then
        self.awardBtn:setEnabled(true)
    else
        self.awardBtn:setEnabled(false)
    end

    if vo.allServerNum>vo.totalAtt then
        vo.allServerNum=vo.totalAtt
    end
    self.priLb:setString(getlocal("ac_lighttower_tab1_persion",{vo.perNum}))
    self.allLb:setString(getlocal("ac_lighttower_tab1_allServer",{vo.allServerNum,vo.totalAtt}))
    self.costLb:setString(vo.tkInfo.gem)

    if self.taskBkg then
        self.taskBkg:removeFromParentAndCleanup(true)
        self.taskBkg=nil
    end
    local size=25
    if G_isLongLanguage() then
        size=20
    end
    local tkData=vo.changedTask[vo.tkInfo.id]
    local taskBkg =LuaCCScale9Sprite:createWithSpriteFrameName("acLighttower_bkg.png",CCRect(75, 10, 1, 1),function()end)
    taskBkg:setAnchorPoint(ccp(0,0))
    taskBkg:setContentSize(CCSizeMake(G_VisibleSizeWidth-60, 123))
    taskBkg:setPosition(ccp(30, 135))
    self.bgLayer:addChild(taskBkg)
    self.taskBkg=taskBkg

    local titleStr=getlocal("activity_chunjiepansheng_" .. tkData.key .. "_title",{vo.tkInfo.cu,vo.tkInfo.con})
    local taskLb=GetTTFLabel(titleStr,size)
    taskLb:setAnchorPoint(ccp(0,1))
    taskLb:setPosition(ccp(10,taskBkg:getContentSize().height-5))
    taskBkg:addChild(taskLb)

    local taskReward=FormatItem(tkData.reward[vo.tkInfo.l])
    local jifen=tkData.attribute[vo.tkInfo.l]
    local ink=0
    for k,v in pairs(taskReward) do
        local icon,iconScale=G_getItemIcon(v,70,true,self.layerNum,function()end)
        icon:setTouchPriority(-(self.layerNum-1)*20-2)
        icon:setAnchorPoint(ccp(0,0))
        icon:setPosition(30+(k-1)*90,5)
        taskBkg:addChild(icon)
        local numLb=GetTTFLabel("x"..FormatNumber(v.num),25/iconScale)
        numLb:setAnchorPoint(ccp(1,0))
        numLb:setTag(88)
        numLb:setPosition(icon:getContentSize().width-5,5)
        icon:addChild(numLb)
        ink=k
    end

    if jifen and jifen>0 then
        local dengStr=self:getDengStr()
        local icon=CCSprite:createWithSpriteFrameName(dengStr)
        icon:setScale(0.7)
        icon:setAnchorPoint(ccp(0,0))
        icon:setPosition(30+ink*90,5)
        self.flyPosSp=icon
        taskBkg:addChild(icon)
        local numLb=GetTTFLabel("x"..jifen,25)
        numLb:setAnchorPoint(ccp(1,0))
        numLb:setPosition(icon:getContentSize().width-5,5)
        icon:addChild(numLb)
    end

    --0任务未完成 1可领取
    if vo.tkInfo.r==0 then
        self.autoBtn:setEnabled(true)
        self.gotoBtn:setEnabled(true)
        self.gotoBtn:setVisible(true)
        self.gotoBtn2:setVisible(false)
    elseif vo.tkInfo.r==1 then
        self.autoBtn:setEnabled(false)
        self.gotoBtn:setEnabled(true)
        self.gotoBtn:setVisible(false)
        self.gotoBtn2:setVisible(true)
    else
        self.autoBtn:setEnabled(false)
        self.gotoBtn:setEnabled(false)
        self.gotoBtn:setVisible(true)
        self.gotoBtn2:setVisible(false)
    end
end

-- 添加烟花效果  粒子特效
function  acLighttowerTab1:playSmokeParticles(parentSp)
    --存储所有粒子
    self.particleS = {}
    local posTb={ {G_VisibleSizeWidth*0.25,G_VisibleSizeHeight*0.65},
                  {G_VisibleSizeWidth*0.33,G_VisibleSizeHeight*0.55},
                  {G_VisibleSizeWidth*0.5,G_VisibleSizeHeight*0.5},
                  {G_VisibleSizeWidth*0.66,G_VisibleSizeHeight*0.55},
                  {G_VisibleSizeWidth*0.75,G_VisibleSizeHeight*0.65},
                }
    for i=1,5 do
        
        local function callFun()  
            local p = CCParticleSystemQuad:create("public/SMOKE.plist")
            p.positionType = kCCPositionTypeFree
            p:setPosition(ccp(posTb[i][1], posTb[i][2]))
            parentSp:addChild(p,self.layerNum+1)
            table.insert(self.particleS,p)
        end

        if i==2 or i==4 then
            local acArr = CCArray:create()
            local callBackFun = CCCallFunc:create(callFun)
            local delayTime = CCDelayTime:create(0.3)
            acArr:addObject(delayTime)
            acArr:addObject(callBackFun)
            local seq = CCSequence:create(acArr)
            parentSp:runAction(seq)
        else
            callFun()
        end
    end
    -- 返回粒子精灵，交给其他类维护
    return self.particleS
end

-- 移除粒子精灵
function acLighttowerTab1:removeSmokeParticles()
    self.bgLayer:stopAllActions()
    if self.particleS then
        for k,v in pairs(self.particleS) do
            if v then
                v:removeFromParentAndCleanup(true)
                v = nil
                self.particleS[k]=nil
            end
        end
    end
end

function acLighttowerTab1:dispose()
    self:removeSmokeParticles()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end