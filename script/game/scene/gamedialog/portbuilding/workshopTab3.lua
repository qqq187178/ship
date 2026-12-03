workshopTab3={}

function workshopTab3:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.timeTb={}

    G_ap("public/acNewUI")
  return nc
end

-- 通用界面，不同的逻辑放到这里
function workshopTab3:getDiffTb()
    local diffTb={}
    diffTb.tipStr="noProduceItem"
    diffTb.allVo=workShopSlotVoApi:getAllSolts()
    return diffTb
end

function workshopTab3:getTimeTb(index)
    local leftTime,totalTime=workShopSlotVoApi:getLeftTimeAndTotalTimeBySlotid(tonumber(self.workShopSoltTab[index].slotId))
    return leftTime,totalTime
end

function workshopTab3:getSoltVo(index)
    local vo=workShopSlotVoApi:getSlotBySlotid(index)
    return vo
end

function workshopTab3:getMakeStatue(index)
    local result,reason=workShopApi:checkSuperProduceBeforeSendServer(self.workShopSoltTab[index].slotId)
    return result,reason
end

-- 1生产船 2改造船
function workshopTab3:getType()
    local type=1
    if self.bid==11 or self.bid==12 then
        type=1
    elseif self.bid==13 then
        type=2
    end
    return type
end

function workshopTab3:init(layerNum, bid, tabClkFun)
    self.bgLayer=CCLayer:create()
    self.tabClkFun=tabClkFun
    self.bid=bid
    self.layerNum=layerNum

    G_addSp(self.bgLayer, ccp(0,0), "ac_newBkg.jpg", {anchorCcp=ccp(0,0), childNum=2})

    self.workShopSoltTab=self:getDiffTb().allVo

    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(tvCallBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW, G_SH-160),nil)--4是上下间隔
    self.tv:setPosition(ccp(0,0))
    self.tv:setTableViewTouchPriority(-(layerNum-1)*20-3)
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

function workshopTab3:updateUI(cell)
    self.timeTb={}
    self.workShopSoltTab=self:getDiffTb().allVo
    self.tv:reloadData()
    if SizeOfTable(self.workShopSoltTab)<1 then
        self.tipsLb:setPositionX(20)
        self.tipsBtn:setPositionX(G_SW*0.5)
    else
        self.tipsLb:setPositionX(9999)
        self.tipsBtn:setPositionX(99999)
    end
end

function workshopTab3:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return SizeOfTable(self.workShopSoltTab)
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(G_SW-10, 135)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local bkgSp=G_addScale9Sp(cell, ccp(10,0), "newUI_bkg.png", CCRect(14,14,1,1), CCSizeMake(G_SW-20,130), {anchorCcp=ccp(0,0), chilNum=1} )
        local pid="p"..self.workShopSoltTab[idx+1].itemId
        local pCfg=propCfg[pid]

        local shipIcon=G_addSp(bkgSp, ccp(10, G_getH(bkgSp)*0.5), pCfg.icon, {anchorCcp=ccp(0,0.5), scale=0.8})
        local shipName = getlocal(pCfg.name).."*"..self.workShopSoltTab[idx+1].itemNum
        local sx=120
        local nameLb=G_addLb(bkgSp, ccp(sx, 100), shipName, 20, {anchorCcp=ccp(0,0.5)})

        local function speedFun(isQuick)
            if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                local function super()
                    if workShopSlotVoApi:getAllSolts()[idx+1]==nil then
                
                        ShowNOSpeed()
                        do
                            return
                        end
                    end
                    local result,reason=workShopApi:checkSuperProduceBeforeSendServer(self.workShopSoltTab[idx+1].slotId)
                    local propName=propCfg[pid].name
                    local name,pic,desc,id,index,eType,equipId,bgname = getItem(pid,"p")
                    local num=tonumber(self.workShopSoltTab[idx+1].itemNum)
                    local award={type="p",key=pid,pic=pic,name=name,num=num,desc=desc,id=id,iconbg=bgname}
                    local reward={award}
                    if result==true then
                        local function serverSuperUpgrade(fn,data)
                              --local retTb=OBJDEF:decode(data)
                              if base:checkServerData(data)==true then  
                                  local propNum=self.workShopSoltTab[idx+1].itemNum
                                  local propNameNew=getlocal(propName)
                                  -- %s*%s
                                  local propInfo = getlocal("vip_tequanlibao_geshihua",{propNameNew,propNum})
                                  local tipStr = getlocal("promptProduceFinish",{propInfo})
                                  local vo =activityVoApi:getActivityVo("speedupdisc")
                                  if vo and activityVoApi:isStart(vo) then
                                      local open = acSpeedUpDiscVoApi:checkIfOpen("prop")
                                      if open and vo.currentCost>0 and vo.rand>0 then
                                          tipStr=tipStr..getlocal("activity_speedupdisc_realDis",{vo.currentCost,vo.rand})
                                          vo:resetDiscountAndCost()
                                      end
                                  end
                                  smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tipStr,28,nil,nil,nil,reward)
                                  G_cancelPush("p".."_"..self.workShopSoltTab[idx+1].slotId,G_ItemProduceTag)

                                  self:updateUI()
                                      --self:tick()
                              end
                        end
                        
                        local pid=tonumber(self.workShopSoltTab[idx+1].itemId)
                        local nums=tonumber(self.workShopSoltTab[idx+1].itemNum)
                        local slotid=self.workShopSoltTab[idx+1].slotId
                        socketHelper:speedUpProps(slotid,pid,nums,serverSuperUpgrade)
                        
                        
                    else
                        if reson ==1 then
                        smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("resourcelimit"),nil,self.layerNum+1)
                        elseif reson==2 then
                            smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("notEnoughGem"),nil,self.layerNum+1)
                            
                        end
                    
                    end
                end
                local leftTime=workShopSlotVoApi:getLeftTimeAndTotalTimeBySlotid(self.workShopSoltTab[idx+1].slotId)   
                local gems=TimeToGems(leftTime)
                local function buyGems()
                    if G_checkClickEnable()==false then
                        do
                            return
                        end
                    end
                    vipVoApi:showRechargeDialog(self.layerNum+1)
                end
                if playerVo.gems<gems then
                    
                    local num=gems-playerVo.gems
                    local smallD=smallDialog:new()
                         smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),buyGems,getlocal("dialog_title_prompt"),getlocal("gemNotEnough",{gems,playerVo.gems,num}),nil,self.layerNum+1)
                else
                    local costStr=getlocal("speedUp",{gems})
                    local addContent
                    local vo =activityVoApi:getActivityVo("speedupdisc")
                    if vo and activityVoApi:isStart(vo) then
                        local open = acSpeedUpDiscVoApi:checkIfOpen("prop")
                        if open and vo.speedup and vo.speedup["prop"] then
                          local speedCfg = vo.speedup["prop"]
                          addContent=getlocal("activity_speedupdisc_discount",{math.ceil(speedCfg[1]*gems),math.ceil(speedCfg[2]*gems)})
                        end
                    end
                    if addContent then
                      smallDialog:showSureAndCancle2("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),super,getlocal("dialog_title_prompt"),costStr,addContent,nil,self.layerNum+1)
                    else
                      smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),super,getlocal("dialog_title_prompt"),costStr,nil,self.layerNum+1)
                    end
                end
            end
        end

        local function cancelFun()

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
                    local function serverCancleUpgrade(fn,data)
                          --local retTb=OBJDEF:decode(data)
                          if base:checkServerData(data)==true then
                                
                              G_cancelPush("p".."_"..self.workShopSoltTab[idx+1].slotId,G_ItemProduceTag)
                              workShopApi:cancleProduce(self.workShopSoltTab[idx+1].slotId)
                              self:updateUI()
                          end
                    end
                    
                    local pid=tonumber(self.workShopSoltTab[idx+1].itemId)
                    local nums=tonumber(self.workShopSoltTab[idx+1].itemNum)
                    local slotid=self.workShopSoltTab[idx+1].slotId
                    socketHelper:cancelProps(slotid,pid,nums,serverCancleUpgrade)

                end
                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),callBack,getlocal("dialog_title_prompt"),getlocal("ship_produce_cancel_prompt"),nil,self.layerNum+1)
            end
        end

        local function quickMakeFun()
            speedFun(true)
        end

        if self.workShopSoltTab[idx+1].status==2 then
            G_addLb(bkgSp, ccp(sx, 50), getlocal("newUI_speed_lb23"), 20, {anchorCcp=ccp(0,0.5), fColor=G_ColorRed})

            G_addBtn(bkgSp, self.layerNum, ccp(G_getW(bkgSp)-20,10), getlocal("newUI_speed_lb22"), "newUI_btn1.png", "newUI_btn1.png", quickMakeFun, {anchorCcp=ccp(1,0), scale=0.8})
            G_addSp(bkgSp, ccp(G_getW(bkgSp)-20-60, 66), "IconGold.png", {anchorCcp=ccp(1,0.5), childNum=1})
            local costNum=TimeToGems(self.workShopSoltTab[idx+1].timeConsume)
            G_addLb(bkgSp, ccp(G_getW(bkgSp)-20-60, 66), costNum, 20, {anchorCcp=ccp(0,0.5), childNum=2})

            G_addBtn(bkgSp, self.layerNum, ccp(G_getW(bkgSp)-20,80), getlocal("cancel"), "newUI_btn2.png", "newUI_btn2.png", cancelFun, {anchorCcp=ccp(1,0), scale=0.8})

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
            G_addBtn(bkgSp, self.layerNum, ccp(G_getW(bkgSp)-20,10), getlocal("newUI_speed_lb22"), "newUI_btn1.png", "newUI_btn1.png", speedFun, {anchorCcp=ccp(1,0), scale=0.8})
            G_addBtn(bkgSp, self.layerNum, ccp(G_getW(bkgSp)-20,60), getlocal("cancel"), "newUI_btn2.png", "newUI_btn2.png", cancelFun, {anchorCcp=ccp(1,0), scale=0.8})
        end
        
        return cell
    elseif fn=="ccTouchBegan" then
        isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        isMoved=true
    elseif fn=="ccTouchEnded"  then

    end
end

function workshopTab3:tick()
    if self.speedUpSmallDialog then
        self.speedUpSmallDialog:tick()
    end

    if #self.timeTb>0 then
        local vo=self:getSoltVo(1)
        if vo and self.timeTb[3]==tonumber(self.workShopSoltTab[1].slotId) then
            local leftTime,totalTime=self:getTimeTb(1)
            self.timeTb[1]:setPercentage((totalTime-leftTime)/totalTime*100)
            self.timeTb[2]:setString(GetTimeStr(leftTime))
        else
            self:updateUI()
            do return end
        end
    end
end

function workshopTab3:dispose()
    G_rp("public/acNewUI")
    if self.speedUpSmallDialog then
        self.speedUpSmallDialog:close()
        self.speedUpSmallDialog = nil
    end
end



