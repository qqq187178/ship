acShcjTab1 = {}

function acShcjTab1:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function acShcjTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self:initTableView()
    return self.bgLayer
end

function acShcjTab1:initTableView()
    local vo = acShcjVoApi:getAcVo()
    local cfg = acShcjVoApi:getCfg()

    G_addSp_noPlist(self.bgLayer,"public/acShcj/acShcj_bkg.jpg",ccp(320,G_SH-300),{anchorCcp=ccp(0.5,1)})
    -- self.zhuazi = G_addSp(self.bgLayer,ccp(320,G_SH-80),"acShcj_jiazi.png",{anchorCcp=ccp(0.5,1),childNum=0})
    self.zhuaziNode = CCNode:create()
    self.zhuaziNode:setPosition(320,G_SH-430)
    self.bgLayer:addChild(self.zhuaziNode,2)
    self.zhuazi1 = G_addSp(self.zhuaziNode,ccp(0,0),"acShcj_zhuazi.png",{anchorCcp=ccp(1,0.85),})
    self.zhuazi2 = G_addSp(self.zhuaziNode,ccp(0,0),"acShcj_zhuazi.png",{anchorCcp=ccp(1,0.85),scaleX=-1})
    self.shengzi = G_addSp(self.zhuaziNode,ccp(0,0),"acShcj_shengzi.png",{anchorCcp=ccp(0.5,0.18)})
    self.shengzi:setScaleY(0.5)
    self.zhuazi1:setRotation(-12)
    self.zhuazi2:setRotation(12)
    G_addSp_noPlist(self.bgLayer,"public/acShcj/acShcj_banner.jpg",ccp(320,G_SH-80),{anchorCcp=ccp(0.5,1),childNum=3})
    local timeStr = activityVoApi:getActivityTimeStr(vo.st,vo.et)
    G_addLb(self.bgLayer,ccp(G_SW/2,G_SH-160),getlocal("activity_timeLabel"),20,{anchorCcp=ccp(0.5,1),childNum=4})
    self.timeLb = G_addLb(self.bgLayer,ccp(G_SW/2,G_SH-180),timeStr,20,{anchorCcp=ccp(0.5,1),childNum=4})

    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-50, G_SH-180), 4, "ac_shcj_info",{anchorCcp=ccp(0.5,0.5),childNum=4})

    G_addLb(self.bgLayer,ccp(200,G_SH-230),getlocal("ac_shcj_czDesc"),G_getLS(20,16),{anchorCcp=ccp(0,0.5),childNum=4})

    self.curNum = vo.curCz - vo.gotTimes * cfg.need
    self.maxNum = cfg.need

    self.bkgSp,self.proSp,self.proLb=G_addPro(self.bgLayer, ccp(350,G_SH-270), "acShcj_bar.png", "acShcj_barBg.png", self.curNum, self.maxNum, {anchorX=0.5, childNum=2, proStr=self.curNum.."/"..self.maxNum,scaleX=0.9,childNum=4})
    -- self.proLb:setPositionY(-25)

    local itemCb = function()
        if self.curNum >= self.maxNum then
            local cb = function(fn,data)
                local ret, sData = base:checkServerData(data)
                if ret == true and sData.data.shcj then
                    acShcjVoApi:updata(sData.data.shcj)
                    local vo = acShcjVoApi:getAcVo()
                    if sData.data.shcj.reward then
                        FormatItem2(sData.data.shcj.reward,true,true)
                    end
                    self.p1 = vo.p1
                    self:resetBtn()
                    self.curNum = vo.curCz - vo.gotTimes * cfg.need
                    self.maxNum = cfg.need
                    self.proSp:setScaleX(self.curNum / self.maxNum)
                    self.proLb:setString(self.curNum.."/"..self.maxNum)
                    self.itemEff:setVisible(self.curNum >= self.maxNum and true or false)
                end
            end
            socketHelper:shcj_reward(cb)
        else
            propInfoDialog:create(sceneGame,FormatItem(cfg.rProp)[1],self.layerNum+1)
        end
    end
    G_addItem(self.bgLayer,self.layerNum,ccp(G_SW-60,G_SH-240),80,FormatItem(cfg.rProp)[1],{anchorCcp=ccp(0.5,0.5),isShowNum=true,callFun=itemCb,isShowTip=false,childNum=4})
    self.itemEff = G_addOneEff(self.bgLayer,ccp(G_SW-60,G_SH-240),10,"acShcj_itemEff",{anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},childNum=8})

    self.itemEff:setVisible(self.curNum >= self.maxNum and true or false)

    local logFunc = function()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local cjLog = function(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.shcj then
                local record={}
                for k,v in pairs(sData.data.shcj.report) do
                    local times1 = 0
                    local times2 = 0
                    local times3 = 0
                    local reward = {}
                    for k1,v1 in pairs(v[2]) do
                        table.insert(reward,FormatItem(v1)[1])                    
                    end
                    local color = {G_ColorWhite}
                    local titleS = ""
                    if v[3] == 1 then
                        titleS = getlocal("ac_shcj_dc")
                    elseif v[3] == 2 then
                        titleS = getlocal("ac_shcj_elc")
                    end
                    if v[4] and v[4] == 10 then
                        titleS = titleS .. "x10"
                    end
                    table.insert(record,{award=reward,desc=titleS,time=v[1],colorTb=color})
                end
                local function confirmHandler()
                end
                require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"
                acMingjiangpeiyangSmallDialog:showRewardsRecordDialog("TankInforPanel.png",CCSizeMake(550,G_VisibleSizeHeight-300),CCRect(130, 50, 1, 1),getlocal("activity_customLottery_RewardRecode"),record,false,self.layerNum+1,confirmHandler,true,10)
            end
        end
        socketHelper:shcj_report(cjLog)
    end
    G_addBtn(self.bgLayer,self.layerNum,ccp(G_SW-50,G_SH-360),"","ac_common_img2.png","ac_common_img2.png",logFunc,{anchorCcp=ccp(0.5,0.5)})

    self.rewardPosTb = {
        ccp(100,G_SH-630),
        ccp(260,G_SH-640),
        ccp(385,G_SH-745),
        ccp(560,G_SH-670),
        ccp(110,G_SH-850),
        ccp(340,G_SH-910),
        ccp(560,G_SH-850),
    }
    if G_isIPad(1,2) == 1 then
        self.rewardPosTb = {
            ccp(100,G_SH-565),
            ccp(260,G_SH-575),
            ccp(385,G_SH-680),
            ccp(560,G_SH-605),
            ccp(110,G_SH-785),
            ccp(340,G_SH-845),
            ccp(560,G_SH-785),
        }
    end
    self.rewardScaleTb = {1.1,0.6,0.8,1,0.9,0.9,1}
    self.rewardRotTb = {-15,2,3,-8,5,-10,10}
    local rewards = FormatItem(cfg.p1,nil,true)
    self.iceList = {}
    for k,v in pairs(rewards) do
        print(G_getAngleByPos(ccp(320,G_SH-80),self.rewardPosTb[k]))
        local ice = G_addSp(self.bgLayer,self.rewardPosTb[k],"acShcj_ice.png",{anchorCcp=ccp(0.5,0.5),scale=self.rewardScaleTb[k],childNum=1})
        local item = G_addItem(ice,self.layerNum,ccp(73.5,73.5),85*self.rewardScaleTb[k],v,{anchorCcp=ccp(0.5,0.5),isNoBg=true})
        local mengban = G_addSp(ice,ccp(73.5,73.5),"acShcj_mengban.png",{anchorCcp=ccp(0.5,0.5),scale=self.rewardScaleTb[k]})
        local numBg = G_addSp(item,ccp(85,0),"acShcj_numBg.png",{anchorCcp=ccp(1,0)})
        local numLb = G_addLb(item,ccp(83,2),"x"..v.num,18,{anchorCcp=ccp(1,0)})
        ice:setRotation(self.rewardRotTb[k])
        self.iceList[k] = ice
    end

    self:addIceMove()

    self.slc = false
    if G_commonStringCheck2("ac_shcj_slc") == "1" then
        self.slc = true
    end
    local ffCheck = function()
        if self.slc == false then
            self.slc = true
            G_commonStringSave2("ac_shcj_slc","1")
        else
            self.slc = false
            G_commonStringSave2("ac_shcj_slc","0")
        end
        self.ffSp:setVisible(self.slc)
        self:resetBtn()
    end
    if G_isIPad(1,2) == 1 then
        G_addBtn(self.bgLayer,self.layerNum,ccp(70,G_SH-360),"","newUI_select2.png","newUI_select2.png",ffCheck,{anchorCcp=ccp(1,0.5)})
        self.ffSp = G_addSp(self.bgLayer,ccp(70,G_SH-360),"newUI_select1.png",{anchorCcp=ccp(1,0.5),noTouch=true})
        self.ffSp:setVisible(self.slc)
        G_addLb(self.bgLayer,ccp(100,G_SH-360),getlocal("ac_shcj_slc"),G_getLS(20,16),{anchorCcp=ccp(0,0.5)})
    else
        G_addBtn(self.bgLayer,self.layerNum,ccp(270,140),"","newUI_select2.png","newUI_select2.png",ffCheck,{anchorCcp=ccp(1,0.5)})
        self.ffSp = G_addSp(self.bgLayer,ccp(270,140),"newUI_select1.png",{anchorCcp=ccp(1,0.5),noTouch=true})
        self.ffSp:setVisible(self.slc)
        G_addLb(self.bgLayer,ccp(300,140),getlocal("ac_shcj_slc"),G_getLS(20,16),{anchorCcp=ccp(0,0.5)})
    end

    self.p1 = vo and vo.p1 or 0
    self.needGem = cfg.gemCost1
    if self.slc then
        self.needGem = cfg.gemCost1 * 10
    end
    local danchou = function()
        if playerVoApi:getGems() < self.needGem then
            G_showTipsDialog(getlocal("backstage30055"))
            do return end
        end
        print("普通抽取")
        local cb = function(fn,data)
            local ret, sData = base:checkServerData(data)
            if ret == true and sData.data.shcj then
                acShcjVoApi:updata(sData.data.shcj)
                playerVoApi:setGems(playerVoApi:getGems() - self.needGem)
                if sData.data.shcj.reward then
                    local cb1 = function()
                        FormatItem2(sData.data.shcj.reward,true,true)
                        self:resetBtn()
                    end
                    self:addCjEff(1,sData.data.shcj.ids,cb1)
                end
                G_dadian2("ac_shcj_ptcq",1)
            end
        end
        local times = 1
        if self.slc then
            times = 10
        end
        socketHelper:shcj_lottery(1,times,cb)
    end
    self.goldSp1 = G_addSp(self.bgLayer,ccp(130,100),"IconGold.png",{anchorCcp=ccp(0.5,0.5)})
    self.btnLb1 = G_addLb(self.bgLayer,ccp(160,100),FormatNumber(playerVoApi:getGems()).."/"..self.needGem,20,{anchorCcp=ccp(0,0.5)})
    G_addBtn(self.bgLayer,self.layerNum,ccp(180,50),getlocal("ac_shcj_dc"),"newUI_btn7.png","newUI_btn7.png",danchou,{anchorCcp=ccp(0.5,0.5),scale=0.8})

    self.needP1 = cfg.Cost2
    if self.slc then
        self.needP1 = cfg.Cost2 * 10
    end
    local elc = function()
        if self.p1 < self.needP1 then
            G_showTipsDialog(getlocal("backstage30055"))
            do return end
        end
        print("高级抽取")
        local cb = function(fn,data)
            local ret, sData = base:checkServerData(data)
            if ret == true and sData.data.shcj then
                acShcjVoApi:updata(sData.data.shcj)
                self.p1 = acShcjVoApi:getAcVo().p1
                if sData.data.shcj.reward then
                    local cb1 = function()
                        FormatItem2(sData.data.shcj.reward,true,true)
                        self:resetBtn()
                        self.parent:updateRp()
                        eventDispatcher:dispatchEvent("shcj.resetTv",{})
                    end
                    self:addCjEff(2,sData.data.shcj.ids,cb1)
                end
                G_dadian2("ac_shcj_gjcq",1)
            end
        end
        local times = 1
        if self.slc then
            times = 10
        end
        socketHelper:shcj_lottery(2,times,cb)
    end
    self.goldSp2 = G_addItem(self.bgLayer,self.layerNum,ccp(410,100),40,FormatItem({shcj={p1=1}})[1],{anchorCcp=ccp(0.5,0.5),isNoBg=true})
    self.btnLb2 = G_addLb(self.bgLayer,ccp(440,100),self.p1.."/"..cfg.Cost2,20,{anchorCcp=ccp(0,0.5)})
    G_addBtn(self.bgLayer,self.layerNum,ccp(460,50),getlocal("ac_shcj_elc"),"newUI_btn8.png","newUI_btn8.png",elc,{anchorCcp=ccp(0.5,0.5),scale=0.8})

    local function refreshEventListener(event,data)
        self:resetBtn()
    end
    self.eventListener = refreshEventListener
    eventDispatcher:addEventListener("shcj.resetBtn",refreshEventListener)
    self:resetBtn()
end

function acShcjTab1:resetBtn()
    local vo = acShcjVoApi:getAcVo()
    local cfg = acShcjVoApi:getCfg()
    
    self.p1 = vo and vo.p1 or 0
    self.needGem = cfg.gemCost1
    if self.slc then
        self.needGem = self.needGem * 10
    end

    self.btnLb1:setString(FormatNumber(playerVoApi:getGems()).."/"..self.needGem)
    if playerVoApi:getGems() < self.needGem then
        self.btnLb1:setColor(G_ColorRed)
    else
        self.btnLb1:setColor(G_ColorWhite)
    end

    self.needP1 = cfg.Cost2
    if self.slc then
        self.needP1 = self.needP1 * 10
    end

    self.btnLb2:setString(self.p1.."/"..self.needP1)
    if self.p1 < self.needP1 then
        self.btnLb2:setColor(G_ColorRed)
    else
        self.btnLb2:setColor(G_ColorWhite)
    end
end

function acShcjTab1:addIceMove()
    local moveDel = {2/3,7/6,4/3,1,11/6,5/3,3/2}
    local rotDel = {1/6,2/3,5/6,1/2,4/3,7/6,1}

    for i=1,7,1 do
        self.iceList[i]:stopAllActions()
        self.iceList[i]:setVisible(true)
        self.iceList[i]:setPosition(self.rewardPosTb[i].x,self.rewardPosTb[i].y)
        local move1,move2,move3,rot1,rot2,rot3
        if moveDel[i] <= 1 then
            move1 = CCMoveTo:create(moveDel[i],ccp(self.rewardPosTb[i].x,self.rewardPosTb[i].y+15))
            move2 = CCMoveTo:create(1,ccp(self.rewardPosTb[i].x,self.rewardPosTb[i].y))
            move3 = CCMoveTo:create(1-moveDel[i] ,ccp(self.rewardPosTb[i].x,self.rewardPosTb[i].y+15*(1-moveDel[i])))
        else
            move1 = CCMoveTo:create(moveDel[i]-1,ccp(self.rewardPosTb[i].x,self.rewardPosTb[i].y))
            move2 = CCMoveTo:create(1,ccp(self.rewardPosTb[i].x,self.rewardPosTb[i].y+15))
            move3 = CCMoveTo:create(2-moveDel[i] ,ccp(self.rewardPosTb[i].x,self.rewardPosTb[i].y+15*(moveDel[i]-1)))
        end
        local move = G_getActionSequence({move1,move2,move3})
        if rotDel[i] <= 1 then
            rot1 = CCRotateTo:create(rotDel[i],3)
            rot2 = CCRotateTo:create(1,-3)
            rot3 = CCRotateTo:create(1-rotDel[i],-3+6*(1-rotDel[i]))
        else
            rot1 = CCRotateTo:create(rotDel[i]-1,-3)
            rot2 = CCRotateTo:create(1,3)
            rot3 = CCRotateTo:create(2-rotDel[i],-3+6*(rotDel[i]-1))
        end
        local rot = G_getActionSequence({rot1,rot2,rot3})
        
        local spwan = CCSpawn:createWithTwoActions(move,rot)
        local rep = CCRepeatForever:create(spwan)
        self.iceList[i]:runAction(rep)
    end
end

function acShcjTab1:addCjEff(type,reward,cb)
    local stopAction = function()
        self.shengzi:stopAllActions()
        self.zhuazi1:stopAllActions()
        self.zhuazi2:stopAllActions()
        self.zhuaziNode:stopAllActions()
        self.shengzi:setScaleY(0.5)
        self.zhuazi1:setRotation(-12)
        self.zhuazi2:setRotation(12)
        self.zhuaziNode:setPosition(320,G_SH-430)
        self.zhuaziNode:setRotation(0)
        self:addIceMove()
        self.animLayer:stopAllActions()
        self.animLayer:removeFromParentAndCleanup(true)
        if cb then
            cb()
        end
    end
    self.animLayer = G_addScale9Sp(self.bgLayer,ccp(0,0),"BlackAlphaBg.png",CCRect(1,1,1,1),CCSizeMake(G_SW,G_SH),{anchorCcp=ccp(0,0),opacity=1,callFun=stopAction,layerNum=self.layerNum+1,touchNum=10})
    
    local actionlist0 = CCArray:create()
    local actionlist1 = CCArray:create()
    local actionlist2 = CCArray:create()
    local actionlist3 = CCArray:create()
    for k,v in pairs(reward) do
        local angle = -90-G_getAngleByPos(ccp(320,G_SH-80),self.rewardPosTb[v])
        local rot0 = CCRotateTo:create(0,-90-G_getAngleByPos(ccp(320,G_SH-80),self.rewardPosTb[v]))
        local dist = G_getDistance(320,G_SH-80,self.rewardPosTb[v].x,self.rewardPosTb[v].y)
        local scale = (G_getDistance(320,G_SH-80,self.rewardPosTb[v].x,self.rewardPosTb[v].y)-70)/700
        local move1 = CCMoveTo:create(1,ccp(self.rewardPosTb[v].x+70*math.sin(angle*math.pi/180),self.rewardPosTb[v].y+70*math.cos(angle*math.pi/180)))
        
        local move0 = CCMoveTo:create(0,ccp(320-350*math.sin(angle*math.pi/180),G_SH-80-350*math.cos(angle*math.pi/180)))
        local scale1 = CCCallFunc:create(function ()
            local scaleTo1_1 = CCScaleTo:create(1,1,scale)
            self.shengzi:runAction(scaleTo1_1)
        end)
        local del1_2 = CCDelayTime:create(1)
        local del1_3 = CCDelayTime:create(1)
        local delay1 = CCDelayTime:create(0.5)
        local delay2 = CCDelayTime:create(0.5)
        local rot1_1 = CCRotateTo:create(0.3,30)
        local rot1_2 = CCRotateTo:create(0.3,-30)
        local rot2_1 = CCRotateTo:create(0.18,15)
        local rot2_2 = CCRotateTo:create(0.18,-15)
        local move = CCCallFunc:create(function ()
            self.iceList[v]:stopAllActions()
            local moveTo = CCMoveTo:create(1,ccp(320-400*math.sin(angle*math.pi/180),G_SH-80-400*math.cos(angle*math.pi/180)))
            self.iceList[v]:runAction(moveTo)
            local scaleTo2_1 = CCScaleTo:create(1,1,0.5)
            self.shengzi:runAction(scaleTo2_1)
        end)

        local move2 = CCMoveTo:create(1,ccp(320-350*math.sin(angle*math.pi/180),G_SH-80-350*math.cos(angle*math.pi/180)))
        local del2_2 = CCDelayTime:create(1)
        local del2_3 = CCDelayTime:create(1)
        local moveDone = CCCallFunc:create(function ()
            if type == 1 or k%2 == 0 then
                self.iceList[v]:setPosition(self.rewardPosTb[v].x,self.rewardPosTb[v].y)
                self:addIceMove()
            else
                self.iceList[v]:setVisible(false)
            end
            self.zhuazi1:setRotation(-12)
            self.zhuazi2:setRotation(12)
            self.shengzi:setScaleY(0.5)
        end)
        actionlist0:addObject(rot0)
        actionlist0:addObject(move0)
        actionlist0:addObject(scale1)
        actionlist0:addObject(move1)
        actionlist0:addObject(delay2)
        actionlist0:addObject(move)
        actionlist0:addObject(move2)
        actionlist0:addObject(moveDone)
        actionlist2:addObject(del1_2)
        actionlist2:addObject(rot1_1)
        actionlist2:addObject(rot2_1)
        actionlist2:addObject(del2_2)
        actionlist3:addObject(del1_3)
        actionlist3:addObject(rot1_2)
        actionlist3:addObject(rot2_2)
        actionlist3:addObject(del2_3)
    end
    actionlist0:addObject(CCCallFunc:create(stopAction))
    local seq0 = CCSequence:create(actionlist0)
    local seq2 = CCSequence:create(actionlist2)
    local seq3 = CCSequence:create(actionlist3)

    self.zhuaziNode:runAction(seq0)
    self.zhuazi1:runAction(seq2)
    self.zhuazi2:runAction(seq3)
end

function acShcjTab1:dispose()
    eventDispatcher:removeEventListener("shcj.resetBtn",self.eventListener)
end