acFqzzTab1 = commonDialog:new()

function acFqzzTab1:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function acFqzzTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self:initTableView()
    return self.bgLayer
end

function acFqzzTab1:initTableView()
    local vo = acFqzzVoApi:getAcVo()
    local cfg = vo.acCfg
    local bgStr = "public/acFqzz/acFqzz_bg1.jpg"
    if cfg.version == 2 then
        bgStr = "public/acFqzz/acFqzz_bg1_2.jpg"
    end
    G_addSp_noPlist(self.bgLayer,bgStr,ccp(G_SW/2,G_SH-80),{anchorCcp=ccp(0.5,1)})
    if cfg.version == 1 then
        G_addSp(self.bgLayer,ccp(G_SW/2,G_SH-160-270),acFqzzVoApi:getCenterShipPic(),{anchorCcp=ccp(0.5,0.5)})
    end
    if cfg.version == 3 then
        G_addSp(self.bgLayer,ccp(G_SW/2,G_SH-160-200),acFqzzVoApi:getCenterShipPic(),{anchorCcp=ccp(0.5,0.5)})
    end
    local timeStr = activityVoApi:getActivityTimeStr(vo.st, vo.et)
    G_addLb(self.bgLayer,ccp(G_SW/2,G_SH-160),getlocal("activity_timeLabel"),20,{anchorCcp=ccp(0.5,1)})
    self.timeLb = G_addLb(self.bgLayer,ccp(G_SW/2,G_SH-180),timeStr,20,{anchorCcp=ccp(0.5,1)})

    local infoStr = "ac_fqzz_info"
    if cfg.version >= 2 then
        infoStr = "ac_fqzz_v"..cfg.version.."_info"
    end

    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-50, G_SH-180), 4, infoStr,{anchorCcp=ccp(0.5,0.5)})

    self.curBox = 2
    self.jtLock = true
    if G_commonStringCheck2("ac_fqzz_curBox") ~= nil and G_commonStringCheck2("ac_fqzz_curBox") ~= "" then
        self.curBox = tonumber(G_commonStringCheck2("ac_fqzz_curBox"))
        if self.curBox > #cfg.giftList then
            self.curBox = 1
        end
    end
    if self.curBox == 1 then
        self.curBoxList = {#cfg.giftList,1,2}
    elseif self.curBox == #cfg.giftList then
        self.curBoxList = {#cfg.giftList-1,#cfg.giftList,1}
    else
        self.curBoxList = {self.curBox-1,self.curBox,self.curBox+1}
    end
    local left = function()
        if self.jtLock == true then
            self.jtLock = false
            self:chooseBox(self.curBoxList[1])
        end
    end
    local right = function()
        if self.jtLock == true then
            self.jtLock = false
            self:chooseBox(self.curBoxList[3])
        end
    end
    self.boxBtnList = {}
    self.boxEffList = {}
    self.tzNumLbList = {}
    
    self.buttonMenu = CCMenu:create()
    self.buttonMenu:setPosition(0,0)
    self.buttonMenu:setTouchPriority(-(self.layerNum-1)*20-5)
    self.bgLayer:addChild(self.buttonMenu,2)
    
    local tzInitY = 360
    local tzs = FormatItem(cfg.giftProp)
    for k,v in pairs(tzs) do
        v.num = 0
        local tzPic = G_addItem(self.bgLayer,self.layerNum,ccp(550,tzInitY),50,v,{anchorCcp=ccp(0.5,0.5),isNoBg=true})
        local tzNum = vo.tz["fqzz_"..v.key]
        if tzNum == nil then
            tzNum = 0
        end
        self.tzNumLbList["fqzz_"..v.key] = G_addLb(self.bgLayer,ccp(590,tzInitY),""..tzNum,18,{anchorCcp=ccp(0,0.5)})
        tzInitY = tzInitY - 50
    end

    self:refreshBtn() 


    self.jtMenu = CCMenu:create()
    self.jtMenu:setPosition(0,0)
    self.jtMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    self.bgLayer:addChild(self.jtMenu,3)
    -- self.zjt = G_addBtn(self.jtMenu,self.layerNum,ccp(20,420),"","ac_fqzz_jt1.png","ac_fqzz_jt1.png",left,{anchorCcp=ccp(0.5,0.5),childNum=5})
    -- self.yjt = G_addBtn(self.jtMenu,self.layerNum,ccp(620,420),"","ac_fqzz_jt2.png","ac_fqzz_jt2.png",right,{anchorCcp=ccp(0.5,0.5),childNum=5})
    self.zjt = GetButtonItem6("ac_fqzz_jt1.png",left)
    self.yjt = GetButtonItem6("ac_fqzz_jt2.png",right)
    self.zjt:setPosition(20,380)
    self.yjt:setPosition(620,380)
    self.zjt:setAnchorPoint(ccp(0.5,0.5))
    self.yjt:setAnchorPoint(ccp(0.5,0.5))
    self.jtMenu:addChild(self.zjt)
    self.jtMenu:addChild(self.yjt)
    local cost = FormatItem(cfg.giftList[self.curBox].Cost)
    local needTz = cost[1].num
    local myTz = 0
    if vo and vo.tz and vo.tz["fqzz_"..cost[1].key] then
        myTz = vo.tz["fqzz_"..cost[1].key]
    end

    self.rewardBg = G_addSp(self.bgLayer,ccp(G_SW/2,220),"ac_fqzz_rewardBg.png",{anchorCcp=ccp(0.5,0.5)})
    local lbTitle = getlocal("ac_fqzz_lbzs"..self.curBox)
    if cfg.version >= 2 then
        lbTitle = getlocal("ac_fqzz_lbzs"..self.curBox.."_v"..cfg.version)
    end
    self.lbzs = G_addWrapLb(self.bgLayer,ccp(G_SW/2,280),lbTitle,G_getLS(20,14),180,{anchorCcp=ccp(0.5,0.5),lbType="center"})
    G_addWrapLb(self.bgLayer,ccp(G_SW/2,360),getlocal("ac_fqzz_gzTip"),G_getLS(20,16),300,{anchorCcp=ccp(0.5,0.5),lbType="center"})
    G_addSp(self.bgLayer,ccp(G_SW/2,320),"ac_fqzz_sjt.png",{anchorCcp=ccp(0.5,0.5)})
    self:showReward()

    local num1 = cfg.giftList[self.curBox].buyLimit
    if vo and vo.buyTimes and vo.buyTimes[self.curBox] then
        num1 = cfg.giftList[self.curBox].buyLimit-vo.buyTimes[self.curBox]
    end
    local num2 = cfg.giftList[self.curBox].buyLimit
    self.xgLb = G_addLb(self.bgLayer,ccp(G_SW/2,100),getlocal("ac_fqzz_xiangou",{num1,num2}),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
    local buyFunc = function()
        local getGiftCb = function(fn,data)
            local ret, sData = base:checkServerData(data)
            if ret == true and sData.data.fqzz then
                G_dadian2("ac_fqzz_getBox_"..self.curBox,1)
                acFqzzVoApi:updateData(sData.data.fqzz)
                self:chooseBox(self.curBox)
                if cfg.giftList[self.curBox].giftType == 1 then
                    playerVoApi:setGems(playerVoApi:getGems()-cfg.giftList[self.curBox].price)
                end
            end
            if ret == true and sData.data.rewards then
                FormatItem2(sData.data.rewards,true,true)
            end
        end
        if vo and vo.getRwTimes and vo.buyTimes and vo.buyTimes[self.curBox] > vo.getRwTimes[self.curBox] then
            socketHelper:fqzz_getGiftReward(getGiftCb,self.curBox)
        else
            if cfg.giftList[self.curBox].giftType == 1 then
                if playerVoApi:getGems() < cfg.giftList[self.curBox].price then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("notEnoughGem"),28)
                else
                    socketHelper:fqzz_getGiftReward(getGiftCb,self.curBox)
                end
            else
                --直购测试
                local parStr=(zgmatchCfg.fqzz+cfg.giftList[self.curBox].price-1).."_"..self.curBox
                if G_curPlatName()=="0" then
                    ------- 直购测试接口 --------
                    local function callBack()
                        G_closeAllCommonDialog()
                    end
                    -- socketHelper:fqzz_testCharge(callBack,self.curBox)
                    socketHelper:jzpy_testPay(parStr,callBack)
                    ----- 直购测试接口 --------
                else
                    G_gotoPay(cfg.giftList[self.curBox].price,parStr,self.layerNum)
                    -- if self.pIsG == true then
                    --     G_goZeroPay(cfg.giftList[self.curBox].price,parStr,self.layerNum)
                    -- else
                    --     vipVoApi:gotoRecharge_forZeroPay(cfg.giftList[self.curBox].price, parStr)
                    -- end
                    G_closeAllCommonDialog()
                end
            end
        end
    end
    local priceStr = ""
    self.gemPic = G_addSp(self.bgLayer,ccp(G_SW/2-40,50),"IconGold.png",{anchorCcp=ccp(0.5,0.5)})
    self.gemPic:setVisible(false)
    if vo and vo.getRwTimes and vo.buyTimes and vo.buyTimes[self.curBox] > vo.getRwTimes[self.curBox] then
        priceStr = getlocal("daily_scene_get")
        self.gemPic:setVisible(false)
    else
        if cfg.giftList[self.curBox].giftType == 1 then
            priceStr = ""..cfg.giftList[self.curBox].price
            self.gemPic:setVisible(true)
        else
            local moneyNum,mType= G_getMoneyName(cfg.giftList[self.curBox].price)
            priceStr=getlocal("ac_dybjj_lb1",{moneyNum,mType})
            self.gemPic:setVisible(false)
        end
    end

    local buyTip = function()
        if vo and vo.upgraded and vo.upgraded[self.curBox] == 0 and vo.getRwTimes and vo.buyTimes and vo.buyTimes[self.curBox] <= vo.getRwTimes[self.curBox] then
            -- local zoneId=base.curZoneID
            -- local uid=playerVoApi:getUid()
            -- local key=zoneId.."@"..uid.."@dailyPrompt".."@".."ac_fqzz_gmts"
            -- local valueStr=CCUserDefault:sharedUserDefault():getStringForKey(key)
            -- if valueStr==nil or valueStr=="" then
            --     return true 
            -- else
            --     valueStr = tonumber(valueStr) or 0
            --     if G_isToday(valueStr)==true then
            --         buyFunc()
            --     else
            --         G_showDailyPromptSmallDialog(self.layerNum+1,{name="ac_fqzz_gmts",content=getlocal("ac_fqzz_gbxswgz")},buyFunc)
            --     end
            -- end
            local params = {}
            params.content = getlocal("ac_fqzz_gbxswgz")
            params.name = "ac_fqzz_gmts"
            if self:checkNeedPrompt(params.name)==true then
                G_showDailyPromptSmallDialog(self.layerNum+1,params,buyFunc)
            else
                buyFunc()
            end
        else
            buyFunc()
        end
    end
    
    self.buyBtn ,self.buyMenu,self.buyStr= G_addBtn(self.bgLayer,self.layerNum,ccp(G_SW/2,50),priceStr,"newUI_btn2.png","newUI_btn2.png",buyTip,{anchorCcp=ccp(0.5,0.5),childNum=0})
    self.vipPic = G_addSp(self.bgLayer,ccp(500,30),"vipPoint.png",{anchorCcp=ccp(0.5,0.5)})
    self.vipPic:setScale(0.5)
    self.vipLb = G_addLb(self.bgLayer,ccp(580,30),"0",G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
    if cfg.giftList[self.curBox].giftType == 2 then
        self.vipLb:setString(""..cfg.giftList[self.curBox].vipPoint)
        self.vipLb:setVisible(true)
        self.vipPic:setVisible(true)
    else
        self.vipLb:setVisible(false)
        self.vipPic:setVisible(false)
    end
    if num1 == 0 and not(vo and vo.getRwTimes and vo.buyTimes and vo.buyTimes[self.curBox] > vo.getRwTimes[self.curBox]) then
        self.buyBtn:setEnabled(false)
    else
        self.buyBtn:setEnabled(true)
    end
    
end

function acFqzzTab1:chooseBox(idx)
    G_commonStringSave2("ac_fqzz_curBox",""..idx)
    local vo = acFqzzVoApi:getAcVo()
    local cfg = vo.acCfg

    local moveFlag = 0
    if idx == self.curBox then
        moveFlag = 0
    elseif idx == 1 and self.curBox == #cfg.giftList then
        moveFlag = -1
    elseif idx == #cfg.giftList and self.curBox == 1 then
        moveFlag = 1
    elseif idx > self.curBox then
        moveFlag = -1
    elseif idx < self.curBox then
        moveFlag = 1
    end

    self.curBox = idx
    if self.curBox == 1 then
        self.curBoxList = {#cfg.giftList,1,2}
    elseif self.curBox == #cfg.giftList then
        self.curBoxList = {#cfg.giftList-1,#cfg.giftList,1}
    else
        self.curBoxList = {self.curBox-1,self.curBox,self.curBox+1}
    end
    local unLockJt = function()
        self.jtLock = true
    end
    for k,v in pairs(self.boxBtnList) do
        if k == self.curBoxList[1] then
            if moveFlag == 1 then--向右
                v:setPosition(-160,520)
            end
            local moveTo = CCMoveTo:create(0.5,ccp(80,480))
            local seq = CCSequence:createWithTwoActions(moveTo,CCCallFunc:create(unLockJt))
            v:runAction(seq)
            -- v:setPosition(80,520)
            v:setVisible(true)
            v:setScale(0.9)
        elseif k == self.curBoxList[2] then
            local moveTo = CCMoveTo:create(0.5,ccp(320,460))
            local seq = CCSequence:createWithTwoActions(moveTo,CCCallFunc:create(unLockJt))
            v:runAction(seq)
            -- v:setPosition(320,500)
            v:setVisible(true)
            v:setScale(1)
        elseif k == self.curBoxList[3] then
            if moveFlag == -1 then--向右
                v:setPosition(900,520)
            end
            local moveTo = CCMoveTo:create(0.5,ccp(560,480))
            local seq = CCSequence:createWithTwoActions(moveTo,CCCallFunc:create(unLockJt))
            v:runAction(seq)
            -- v:setPosition(560,520)
            v:setVisible(true)
            v:setScale(0.9)
        else
            local moveTo
            if moveFlag == 1 and ((k==self.curBoxList[3]+1)or(k==1 and self.curBoxList[3] == #cfg.giftList)) then--向右
                moveTo = CCMoveTo:create(0.5,ccp(900,500))
            elseif moveFlag == -1 and ((k==self.curBoxList[1]-1)or(k==#cfg.giftList and self.curBoxList[1] == 1)) then--向左
                moveTo = CCMoveTo:create(0.5,ccp(-160,500))
            end
            if moveTo ~= nil then
                v:runAction(moveTo)
            end
            -- v:setPosition(10000,10000)
            v:setVisible(false)
        end
    end
    self:showReward()
    local num1 = cfg.giftList[self.curBox].buyLimit
    if vo and vo.buyTimes and vo.buyTimes[self.curBox] then
        num1 = cfg.giftList[self.curBox].buyLimit-vo.buyTimes[self.curBox]
    end
    local num2 = cfg.giftList[self.curBox].buyLimit
    self.xgLb:setString(getlocal("ac_fqzz_xiangou",{num1,num2}))
    local priceStr = ""
    if vo and vo.getRwTimes and vo.buyTimes and vo.buyTimes[self.curBox] > vo.getRwTimes[self.curBox] then
        priceStr = getlocal("daily_scene_get")
        self.gemPic:setVisible(false)
    else
        if cfg.giftList[self.curBox].giftType == 1 then
            priceStr = ""..cfg.giftList[self.curBox].price
            self.gemPic:setVisible(true)
        else
            local moneyNum,mType = G_getMoneyName(cfg.giftList[self.curBox].price)
            priceStr=getlocal("ac_dybjj_lb1",{moneyNum,mType})
            self.gemPic:setVisible(false)
        end
    end
    self.buyStr:setString(priceStr)
    if cfg.giftList[self.curBox].giftType == 2 then
        self.vipLb:setString(""..cfg.giftList[self.curBox].vipPoint)
        self.vipLb:setVisible(true)
        self.vipPic:setVisible(true)
    else
        self.vipLb:setVisible(false)
        self.vipPic:setVisible(false)
    end
    if num1 == 0 and not(vo and vo.getRwTimes and vo.buyTimes and vo.buyTimes[self.curBox] > vo.getRwTimes[self.curBox]) then
        self.buyBtn:setEnabled(false)
    else
        self.buyBtn:setEnabled(true)
    end
    local lbTitle = getlocal("ac_fqzz_lbzs"..self.curBox)
    if cfg.version >= 2 then
        lbTitle = getlocal("ac_fqzz_lbzs"..self.curBox.."_v"..cfg.version)
    end
    self.lbzs:setString(lbTitle)
end

function acFqzzTab1:showReward()
    local vo = acFqzzVoApi:getAcVo()
    local cfg = vo.acCfg

    self.rewardBg:removeAllChildrenWithCleanup(true)

    local rewardList
    if vo and vo.upgraded and vo.upgraded[self.curBox] == 1 then
        rewardList = FormatItem(cfg.giftList[self.curBox].r2)
    else
        rewardList = FormatItem(cfg.giftList[self.curBox].r1)
    end

    local initX = G_SW/2-45*(#rewardList-1)
    local initY = 55
    for k,v in pairs(rewardList) do
        G_addItem(self.rewardBg,self.layerNum,ccp(initX,initY),80,v,{anchorCcp=ccp(0.5,0.5),isShowNum=true})
        initX = initX+90
    end
end

function acFqzzTab1:refreshBtn()
    if self.buttonMenu then
        self.buttonMenu:removeAllChildrenWithCleanup(true)
    end
    self.boxBtnList = {}
    local vo = acFqzzVoApi:getAcVo()
    local cfg = vo.acCfg
    local upgradeBox = function()
        require("luascript/script/game/scene/gamedialog/activityAndNote/acFqzzSjDialog")
        local openDialog = acFqzzSjDialog:new()
        local sd = openDialog:init(self.layerNum+1, CCSizeMake(540, 660),self)
        sceneGame:addChild(sd,self.layerNum+1)
    end
    for i=1,#cfg.giftList,1 do
        local changeBox = function()
            if self.jtLock == true then
                if i == self.curBox then
                    upgradeBox()
                else
                    self.jtLock = false
                    self:chooseBox(i)
                end
            end
        end
        local picStr = "ac_fqzz_box"..i..".png"
        if vo and vo.upgraded and vo.upgraded[i] == 1 then
            picStr = "ac_fqzz_box"..i.."_1.png"
        end
        -- local boxBtn = G_addBtn(self.bgLayer,self.layerNum,ccp(0,0),"","ac_fqzz_box"..i..".png","ac_fqzz_box"..i..".png",changeBox,{anchorCcp=ccp(0.5,0.5)})
        local boxBtn = GetButtonItem6(picStr,changeBox)

        boxBtn:setAnchorPoint(ccp(0.5,0.5))
        if i == self.curBoxList[1] then
            boxBtn:setPosition(80,480)
            boxBtn:setVisible(true)
            boxBtn:setScale(0.9)
        elseif i == self.curBoxList[2] then
            boxBtn:setPosition(320,460)
            boxBtn:setVisible(true)
            boxBtn:setScale(1)
        elseif i == self.curBoxList[3] then
            boxBtn:setPosition(560,480)
            boxBtn:setVisible(true)
            boxBtn:setScale(0.9)
        else
            boxBtn:setPosition(10000,10000)
            boxBtn:setVisible(false)
        end
        self.buttonMenu:addChild(boxBtn)
        boxBtn:setTag(100+i)
        local picDi = "ac_fqzz_boxdi_"..cfg.giftList[i].bgColor1..".png"
        local boxDi = G_addSp(boxBtn,ccp(155,114),picDi,{anchorCcp=ccp(0.5,0.5),childNum=-1})
        local boxDiEff = G_addSp(boxBtn,ccp(155,114),"ac_fqzz_diEff"..cfg.giftList[i].bgColor1.."_0.png",{anchorCcp=ccp(0.5,0.5),childNum=1})
        local boxDiAnim = G_getImageSequenceAnimate("ac_fqzz_diEff"..cfg.giftList[i].bgColor1.."_",0,9,0.1,true)
        boxDiEff:runAction(boxDiAnim)
        boxDiEff:setScale(2)
        local jtEff = G_addSp(boxBtn,ccp(100,250),"ac_fqzz_jtEff_0.png",{anchorCcp=ccp(0.5,0.5)})
        local jtAnim = G_getImageSequenceAnimate("ac_fqzz_jtEff_",0,9,0.1,true)
        jtEff:runAction(jtAnim)
        local cost = FormatItem(cfg.giftList[i].Cost)
        local needTz = cost[1].num
        local myTz = 0
        if vo and vo.tz and vo.tz["fqzz_"..cost[1].key] then
            myTz = vo.tz["fqzz_"..cost[1].key]
        end
        jtEff:setVisible(vo and vo.upgraded and vo.upgraded[i] == 0 and needTz<=myTz)

        self.boxBtnList[i] = boxBtn
    end
    for k,v in pairs(self.tzNumLbList) do
        if vo.tz[k] then
            v:setString(""..vo.tz[k])
        else
            v:setString("0")
        end
    end
end

function acFqzzTab1:checkNeedPrompt(name)
	local zoneId=base.curZoneID
    local uid=playerVoApi:getUid()
    local key=zoneId.."@"..uid.."@dailyPrompt".."@"..name
    local valueStr=CCUserDefault:sharedUserDefault():getStringForKey(key)
    if valueStr==nil or valueStr=="" then
    	return true 
    else
    	valueStr = tonumber(valueStr) or 0
    	if G_isToday(valueStr)==true then
	    	return false
	    else
	    	return true
	    end
    end
end