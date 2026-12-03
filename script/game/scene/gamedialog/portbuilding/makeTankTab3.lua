makeTankTab3={}

function makeTankTab3:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.timeTb={}

    G_ap("public/acNewUI")
  return nc
end

-- 通用界面，不同的逻辑放到这里
function makeTankTab3:getDiffTb()
    local diffTb={}
    if self.bid==11 or self.bid==12 then
        diffTb.tipStr="noProdeceTank"
        diffTb.allVo=tankSlotVoApi:getAllSolts(self.bid)
    elseif self.bid==13 then
        diffTb.tipStr="noUpgradeTank"
        diffTb.allVo=tankUpgradeSlotVoApi:getAllSolts(self.bid)
    end
    return diffTb
end

function makeTankTab3:getTimeTb(index)
    local leftTime,totalTime
    if self.bid==11 or self.bid==12 then
        leftTime,totalTime=tankSlotVoApi:getLeftTimeAndTotalTimeBySlotid(self.bid,tonumber(self.tankSoltTab[index].slotId))
    elseif self.bid==13 then
        leftTime,totalTime=tankUpgradeSlotVoApi:getLeftTimeAndTotalTimeBySlotid(self.bid,tonumber(self.tankSoltTab[index].slotId))
    end
    return leftTime,totalTime
end

function makeTankTab3:getSoltVo(index)
    local vo
    if self.bid==11 or self.bid==12 then
        vo=tankSlotVoApi:getSlotBySlotid(self.bid,tonumber(self.tankSoltTab[index].slotId))
    elseif self.bid==13 then
        vo=tankUpgradeSlotVoApi:getSlotBySlotid(self.bid,tonumber(self.tankSoltTab[index].slotId))
    end
    return vo
end

function makeTankTab3:getMakeStatue(index)
    local result,reason
    if self.bid==11 or self.bid==12 then
        result,reason=tankVoApi:checkSuperUpgradeBeforeSendServer(self.bid,self.tankSoltTab[index].slotId)
    elseif self.bid==13 then
        result,reason=tankVoApi:checkUpgradeReBeforeSendServer(self.bid,self.tankSoltTab[index].slotId)
    end
    return result,reason
end

-- 1生产船 2改造船
function makeTankTab3:getType()
    local type=1
    if self.bid==11 or self.bid==12 then
        type=1
    elseif self.bid==13 then
        type=2
    end
    return type
end

function makeTankTab3:init(layerNum, bid, tabClkFun)
    self.bgLayer=CCLayer:create()
    self.tabClkFun=tabClkFun
    self.bid=bid
    self.layerNum=layerNum

    G_addSp(self.bgLayer, ccp(0,0), "ac_newBkg.jpg", {anchorCcp=ccp(0,0), childNum=2})

    self.tankSoltTab=self:getDiffTb().allVo

    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(tvCallBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW, G_SH-160),nil)--4是上下间隔
    self.tv:setPosition(ccp(0,0))
    self.tv:setTableViewTouchPriority(-(layerNum-1)*20-4)
    self.tv:setMaxDisToBottomOrTop(80)
    self.bgLayer:addChild(self.tv,2)

    local diffTb=self:getDiffTb()
    self.tipsLb=G_addWrapLb(self.bgLayer, ccp(20, G_SH*0.5), getlocal(diffTb.tipStr), 22, 600, {lbType="center"})
    local function goFun()
        if self.tabClkFun then
            self.tabClkFun()
        end
    end
    local menu,tipsBtn=G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW*0.5, G_SH*0.4), getlocal("jumpButton"), "newUI_btn.png", "newUI_btn_down.png", goFun, {anchorCcp=ccp(0.5,0.5), childNum=3, touchNum=3})
    self.tipsBtn=tipsBtn

    return self.bgLayer
end

function makeTankTab3:updateUI(cell)
    self.timeTb={}
    self.tankSoltTab=self:getDiffTb().allVo
    self.tv:reloadData()
    if SizeOfTable(self.tankSoltTab)<1 then
        self.tipsLb:setPositionX(20)
        self.tipsBtn:setPositionX(G_SW*0.5)
    else
        self.tipsLb:setPositionX(9999)
        self.tipsBtn:setPositionX(99999)
    end
end

function makeTankTab3:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return SizeOfTable(self.tankSoltTab)
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(G_SW-10, 135)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local bkgSp=G_addScale9Sp(cell, ccp(10,0), "newUI_bkg.png", CCRect(14,14,1,1), CCSizeMake(G_SW-20,130), {anchorCcp=ccp(0,0), chilNum=1} )
        local shipPic=tankCfg[tonumber(self.tankSoltTab[idx+1].itemId)].icon
        local shipIcon=G_addSp(bkgSp, ccp(10, G_getH(bkgSp)*0.5), shipPic, {anchorCcp=ccp(0,0.5), scale=0.6})
        local shipName = getlocal(tankCfg[tonumber(self.tankSoltTab[idx+1].itemId)].name).."*"..self.tankSoltTab[idx+1].itemNum
        local sx=120
        local nameLb=G_addLb(bkgSp, ccp(sx, 100), shipName, 20, {anchorCcp=ccp(0,0.5)})


        local function speedFun(isQuick)
            -- 0604添加tv拖动判断
            if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)

                local pType=self:getType()
                local function superCreateHandler()                    
                    local tankname=getlocal(tankCfg[self:getSoltVo(idx+1).itemId].name)

                    local name,pic,desc,id,index,eType,equipId,bgname = getItem(self.tankSoltTab[idx+1].itemId,"o")
                    local num=tonumber(self.tankSoltTab[idx+1].itemNum)
                    local award={type="o",key="a" .. self.tankSoltTab[idx+1].itemId,pic=pic,name=name,num=num,desc=desc,id=id,iconbg=bgname}
                    local reward={award}

                    local function super()
                        if self:getDiffTb().allVo[idx+1]==nil then
                    
                            ShowNOSpeed()
                            do
                                return
                            end
                        end
                        local result,reason=self:getMakeStatue(idx+1)
                        print("jdsljfsldfj....", result, G_isFirtMakeShip())
                        if result==true or G_isFirtMakeShip() == true then
                            local function serverSuperUpgrade2(fn,data)
                              if base:checkServerData(data)==true then
                                local getTip = getlocal("promptProduceFinish",{tankName})
                                local vo =activityVoApi:getActivityVo("speedupdisc")
                                if vo and activityVoApi:isStart(vo) then
                                    local open = acSpeedUpDiscVoApi:checkIfOpen("tankdiy")
                                    if open and vo.currentCost>0 and vo.rand>0 then
                                       getTip=getTip..getlocal("activity_speedupdisc_realDis",{vo.currentCost,vo.rand})
                                       vo:resetDiscountAndCost()
                                    end
                                end
                                if self.speedUpSmallDialog ~= nil then
                                    self.speedUpSmallDialog:close()
                                    self.speedUpSmallDialog = nil
                                end
                                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getTip,28,nil,nil,nil,reward)
                                G_cancelPush("t"..self.bid.."_"..self.tankSoltTab[idx+1].slotId,G_TankUpgradeTag)
                                tankVoApi:cancleUpgrade(self.bid,self.tankSoltTab[idx+1].slotId)
                                self:updateUI()
                              end
                            end

                            local function serverSuperUpgrade(fn,data)
                                if base:checkServerData(data)==true then
                                    local tankNum=self.tankSoltTab[idx+1].itemNum
                                    if tankNum > 0 and chapterTaskVoApi then
                                        chapterTaskVoApi:addTaskProgressByType("jq6",tankNum,self.tankSoltTab[idx+1].itemId)
                                    end
                                    -- %s艘%s
                                    local tankInfo = getlocal("task_name_group_t",{tankNum,tankname})
                                    local finishedTip = getlocal("promptProduceFinish",{tankInfo})
                                    local vo =activityVoApi:getActivityVo("speedupdisc")
                                    if vo and activityVoApi:isStart(vo) then
                                        local open = acSpeedUpDiscVoApi:checkIfOpen("tankadd")
                                        if open and vo.currentCost>0 and vo.rand>0 then
                                           finishedTip=finishedTip..getlocal("activity_speedupdisc_realDis",{vo.currentCost,vo.rand})
                                           vo:resetDiscountAndCost()
                                        end
                                    end
                                    if self.speedUpSmallDialog ~= nil then
                                        self.speedUpSmallDialog:close()
                                        self.speedUpSmallDialog = nil
                                    end
                                    smallDialog:showTipsDialog("SuccessPanelSmall.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),finishedTip,28)
                                    require "luascript/script/game/scene/gamedialog/newTipSmallDialog"
                                    newTipSmallDialog:showNewTipsDialog(reward,self.layerNum+1)

                                    G_cancelPush("t"..self.bid.."_"..self.tankSoltTab[idx+1].slotId,G_TankProduceTag)
                                    self:updateUI()
                                    if newGuidMgr:isNewGuiding() == true then
                                        print("新手引导：坦克生产加速完成")
                                        newGuidMgr:toNextStep()
                                    end
                                end
                            end
                            local tid=tonumber(self.tankSoltTab[idx+1].itemId)
                            local nums=tonumber(self.tankSoltTab[idx+1].itemNum)
                            local slotid=tonumber(self.tankSoltTab[idx+1].slotId)
                            

                            if pType==1 then
                                socketHelper:speedupTanks(self.bid,slotid,tid,nums,serverSuperUpgrade)
                            elseif pType==2 then
                                socketHelper:speedupUpgradeTanks(self.bid,slotid,tid,nums,serverSuperUpgrade2)
                            end
                        else
                            if reson ==1 then
                                smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("resourcelimit"),nil,self.layerNum+2)
                            elseif reson==2 then
                                smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("notEnoughGem"),nil,self.layerNum+2)

                            end
                        
                        end
                    end
                    local leftTime,totalTime
                    if isQuick and isQuick==true then
                        leftTime=self.tankSoltTab[idx+1].timeConsume
                    else
                        leftTime,totalTime=self:getTimeTb(idx+1)
                    end
                    local gems=TimeToGems(leftTime)
                    local function buyGems()
                        if G_checkClickEnable()==false then
                            do
                                return
                            end
                        end
                        vipVoApi:showRechargeDialog(self.layerNum+1)

                    end
                    local tipStr = getlocal("speedUp",{gems})
                    if G_isFirtMakeShip() == true then
                        super()
                    elseif playerVo.gems<gems then
                        
                        local num=gems-playerVo.gems
                        local smallD=smallDialog:new()
                        smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),buyGems,getlocal("dialog_title_prompt"),getlocal("gemNotEnough",{gems,playerVo.gems,num}),nil,self.layerNum+2)
                    elseif pType==2 then
                        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),super,getlocal("dialog_title_prompt"),tipStr,nil,self.layerNum+2)
                    else
                        local addContent
                        local vo =activityVoApi:getActivityVo("speedupdisc")
                        if vo and activityVoApi:isStart(vo) then
                            local open = acSpeedUpDiscVoApi:checkIfOpen("tankadd")
                            if open and vo.speedup and vo.speedup["tankadd"] then
                              local speedCfg = vo.speedup["tankadd"]
                              addContent=getlocal("activity_speedupdisc_discount",{math.ceil(speedCfg[1]*gems),math.ceil(speedCfg[2]*gems)})
                            end
                        end
                        if addContent then
                            smallDialog:showSureAndCancle2("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),super,getlocal("dialog_title_prompt"),tipStr,addContent,nil,self.layerNum+2)
                        else
                            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),super,getlocal("dialog_title_prompt"),tipStr,nil,self.layerNum+2)
                        end
                    end
                end
                --使用加速道具
                if base.speedUpPropSwitch==1 and isQuick~=true and G_isFirtMakeShip() == false then
                    if self.speedUpSmallDialog ~= nil then
                        self.speedUpSmallDialog:close()
                        self.speedUpSmallDialog = nil
                    end
                    local function callFun()
                        self:updateUI()
                    end
                    require "luascript/script/componet/speedUpPropSmallDialog"
                    self.speedUpSmallDialog=speedUpPropSmallDialog:new(pType+2,{self.bid,self.tankSoltTab[idx+1].slotId},superCreateHandler)
                    self.speedUpSmallDialog:init(self.layerNum+1, callFun)
                else
                    superCreateHandler()
                end
            end
        end

        local function cancelFun()
            if newGuidMgr:isNewGuiding() == true then
                do return end
            end
            -- 0604添加tv拖动判断
            if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                local function callBack()
                    if self:getDiffTb().allVo[idx+1]==nil then
                
                        ShowNOCancel()
                        do
                            return
                        end
                    end
                    local function serverCancle(fn,data)
                          if base:checkServerData(data)==true then
                            if pType==1 then
                                G_cancelPush("t"..self.bid.."_"..self.tankSoltTab[idx+1].slotId,G_TankProduceTag)
                            else
                                G_cancelPush("t"..self.bid.."_"..self.tankSoltTab[idx+1].slotId,G_TankUpgradeTag)
                            end
                            if tonumber(self.bid)==13 then
                                tankVoApi:cancleUpgrade(self.bid,self.tankSoltTab[idx+1].slotId)
                            else
                                tankVoApi:cancleProduce(self.bid,self.tankSoltTab[idx+1].slotId)
                            end
                            self:updateUI()

                          end

                    end
                    local tid=tonumber(self.tankSoltTab[idx+1].itemId)
                    local nums=tonumber(self.tankSoltTab[idx+1].itemNum)
                    local slotid=tonumber(self.tankSoltTab[idx+1].slotId)
                    local pType=self:getType()
                    if pType==1 then
                        socketHelper:cancleTanks(self.bid,slotid,tid,nums,serverCancle)
                    elseif pType==2 then
                        socketHelper:cancelUpgradeTanks(self.bid,slotid,tid,nums,serverCancle)
                    end

                end
                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),callBack,getlocal("dialog_title_prompt"),getlocal("ship_produce_cancel_prompt"),nil,self.layerNum+1)
            end
        end

        local function quickMakeFun()
            speedFun(true)
        end

        if self.tankSoltTab[idx+1].status==2 then
            G_addLb(bkgSp, ccp(sx, 50), getlocal("newUI_speed_lb23"), 20, {anchorCcp=ccp(0,0.5), fColor=G_ColorRed})

            G_addBtn(bkgSp, self.layerNum, ccp(G_getW(bkgSp)-20,10), getlocal("newUI_speed_lb22"), "newUI_btn1.png", "newUI_btn1.png", quickMakeFun, {touchNum=3,anchorCcp=ccp(1,0), scale=0.8})
            G_addSp(bkgSp, ccp(G_getW(bkgSp)-20-60, 66), "IconGold.png", {anchorCcp=ccp(1,0.5), childNum=1})
            local costNum=TimeToGems(self.tankSoltTab[idx+1].timeConsume)
            G_addLb(bkgSp, ccp(G_getW(bkgSp)-20-60, 66), costNum, 20, {anchorCcp=ccp(0,0.5), childNum=2})

            G_addBtn(bkgSp, self.layerNum, ccp(G_getW(bkgSp)-20,80), getlocal("cancel"), "newUI_btn2.png", "newUI_btn2.png", cancelFun, {touchNum=3,anchorCcp=ccp(1,0), scale=0.8})

        else
            local leftTime,totalTime=self:getTimeTb(idx+1)
            local btnLbY=30
            local progressPosX=sx+159*0.8
            AddProgramTimer(bkgSp,ccp(progressPosX,btnLbY),11,22,"","newUI_proBkg.png","newUI_pro.png",33)
            local progress = tolua.cast(bkgSp:getChildByTag(11),"CCProgressTimer")
            progress:setPercentage((totalTime-leftTime)/totalTime*100)
            bkgSp:getChildByTag(33):setScaleX(0.8)
            progress:setScaleX(0.8)

            local timeSp=G_addSp(bkgSp, ccp(sx, 60), "newUI_timeIcon.png", {anchorCcp=ccp(0,0.5), childNum=2})    
            local proLb=G_addLb(bkgSp, ccp(sx+G_getW(timeSp)+5, 60), GetTimeStr(leftTime), 22, {anchorCcp=ccp(0,0.5)})

            self.timeTb={progress, proLb, idx+1}
            G_addBtn(bkgSp, self.layerNum, ccp(G_getW(bkgSp)-20,13), getlocal("newUI_speed_lb22"), "newUI_btn1.png", "newUI_btn1.png", speedFun, {touchNum=3,anchorCcp=ccp(1,0), scale=0.8})
            G_addBtn(bkgSp, self.layerNum, ccp(G_getW(bkgSp)-20,70), getlocal("cancel"), "newUI_btn2.png", "newUI_btn2.png", cancelFun, {touchNum=3,anchorCcp=ccp(1,0), scale=0.8})
        end
        
        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then
    elseif fn=="ccTouchEnded"  then
    elseif fn=="ccScrollEnable" then
        if newGuidMgr:isNewGuiding() == true then
            return 0
        else
            return 1
        end
    end
end

function makeTankTab3:tick()
    if self.speedUpSmallDialog then
        self.speedUpSmallDialog:tick()
    end

    if #self.timeTb>0 then
        local vo=self:getSoltVo(1)
        if vo and self.timeTb[3]==tonumber(self.tankSoltTab[1].slotId) then
            local leftTime,totalTime=self:getTimeTb(1)
            self.timeTb[1]:setPercentage((totalTime-leftTime)/totalTime*100)
            self.timeTb[2]:setString(GetTimeStr(leftTime))
        else
            self:updateUI()
            do return end
        end
    end
end

function makeTankTab3:dispose()
    G_rp("public/acNewUI")
    if self.speedUpSmallDialog then
        self.speedUpSmallDialog:close()
        self.speedUpSmallDialog = nil
    end
end



