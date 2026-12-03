-- 补给舰科技页签二  add by wangdongqi [2022/02/10]

tenderTechDialogTab2={}

function tenderTechDialogTab2:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    nc.selectPropNum = 2
    nc.allpropSp = {} 
    nc.allselSp = {}
    nc.allTimeLb = {}
	return nc
end

function tenderTechDialogTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent
    self:initTableView()

	return self.bgLayer
end

function tenderTechDialogTab2:initTableView()
    local bkg1 = G_addSp_noPlist(self.bgLayer, "public/tender/tenderTech_bg1_tab2.jpg", ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight - 80), {anchorCcp=ccp(0.5,1), childNum=2})
    G_addInfoBtn(bkg1, self.layerNum, ccp(G_getW(bkg1) - 25, G_getH(bkg1) - 95), 4, "tenderTech_tab2_info", {childNum=10, anchorCcp=ccp(1, 0.5), paramTb={}})

    local bkg2 = G_addSp_noPlist(self.bgLayer, "public/tender/tenderTech_bg2_tab2.jpg", ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight - bkg1:getContentSize().height + G_is5x(150,210)), {anchorCcp=ccp(0.5,1), childNum=2})
    bkg2:setOpacity(0)
   
    self.topBg = G_addSp(bkg1, ccp(G_VisibleSizeWidth*0.5, bkg1:getContentSize().height - G_is5x(280,220)), "tenderTech_center_propbg.png", {anchorCcp=ccp(0.5,0.5),childNum = 2})
    self.topBg:setOpacity(0)
    self:addTop()
    local centerbg = G_addSp(bkg1, ccp(G_VisibleSizeWidth*0.5, bkg1:getContentSize().height - G_is5x(520,460)), "tenderTech_lightbg.png", {anchorCcp=ccp(0.5,0.5),childNum = 2})
    -- 添加四个道具
    for i= 2, 5 do
        local function spCallBack(p1,p2,tag)
            if tag == 3 then
                if(otherGuideMgr.isGuiding and otherGuideMgr.curStep)then
                    if otherGuideMgr.curStep==145 then
                        otherGuideMgr:toNextStep()
                    end
                end
            end
            self.selectPropNum = i
            for j = 2, 5 do
                self.allpropSp[j]:setScale(1)
                if j == self.selectPropNum then
                    self.allpropSp[j]:setScale(1.15)
                end
                self.allselSp[j]:setVisible(false)
                if j == self.selectPropNum then
                    self.allselSp[j]:setVisible(true)
                end
            end
            self.topBg:removeAllChildrenWithCleanup(true)
            self:addTop()

        end
        local propstr = "tenderTech_prop_p"..i..".png"
        local propbg = G_addSp(centerbg, ccp((120 *(i -1)), centerbg:getContentSize().height / 2  - 40), "tenderTech_produceProbg.png", {anchorCcp=ccp(0.5,0.5)})
        self.allpropSp[i] = propbg
        self.allpropSp[i]:setScale(1)
        if i == self.selectPropNum then
            self.allpropSp[i]:setScale(1.15)
        end
        local propsp = G_addSp(propbg, ccp(propbg:getContentSize().width / 2, propbg:getContentSize().height / 2), propstr, {scale = 0.7, childNum = 2,layerNum = 1, touchNum = 90, anchorCcp=ccp(0.5,0.5), callFun = spCallBack})
        propsp:setTag(i)
        local propSelectSp = G_addSp(propbg, ccp(propbg:getContentSize().width / 2, propbg:getContentSize().height / 2), "tenderTech_propselect.png", {scale = 0.8,anchorCcp=ccp(0.5,0.5)})
        self.allselSp[i] = propSelectSp
        self.allselSp[i]:setVisible(false)
        if i == self.selectPropNum then
            self.allselSp[i]:setVisible(true)
        end
    end

  
    self.bottomBg = G_addSp_noPlist(bkg2, "public/tender/tenderTech_bg2_tab2.jpg", ccp(bkg2:getContentSize().width*0.5, bkg2:getContentSize().height*0.5), {anchorCcp=ccp(0.5,0.5), childNum=2})
    self.bottomBg:setOpacity(0)
    self:addBottom()
end      

function tenderTechDialogTab2:addTop()
    local centernode = G_addSp(self.topBg, ccp(self.topBg:getContentSize().width / 2, self.topBg:getContentSize().height / 2), "tenderTech_center_propbg.png", {anchorCcp=ccp(0.5,0.5)})
    -- 添加得到的东西
    local propid = "p"..self.selectPropNum
    local cfg = tenderTechVoApi.techCfg.produceList[propid]
    
    local reward = FormatItem(cfg.getProps, nil, true)
   
    local icon,iconScale = G_getItemIcon(reward[1],120,true,self.layerNum, nil, nil, nil, nil, nil, nil, nil, nil, true, nil, 1)
    icon:setTouchPriority(-(self.layerNum-1)*20-2)
    icon:setAnchorPoint(ccp(0.5,0.5))
    icon:setPosition(ccp(centernode:getContentSize().width /2, centernode:getContentSize().height /2))
    centernode:addChild(icon)
    local numLb=GetTTFLabel("x"..FormatNumber(reward[1].num),30)
    numLb:setPosition(ccp(centernode:getContentSize().width /2, centernode:getContentSize().height /2 - 50))
    centernode:addChild(numLb)

    --添加消耗
    local isAllEnough = true
    local cost =  FormatItem(cfg.needProps, nil, true)
    local itemW1 = 50
    local midW1 = 10
    local sx = 60
    local loc={{centernode:getContentSize().width /2 - 70, centernode:getContentSize().height /2 + 50},
                {centernode:getContentSize().width /2,centernode:getContentSize().height /2 + 90},
                {centernode:getContentSize().width /2 + 70, centernode:getContentSize().height /2 + 50}}
    for k,v in pairs(cost) do
        local icon,iconScale
        icon,iconScale = G_getItemIcon(v,itemW1,true,self.layerNum, nil, nil, nil, nil, nil, nil, nil, nil, true, nil, 1)
        icon:setTouchPriority(-(self.layerNum-1)*20-2)
        icon:setAnchorPoint(ccp(0.5,0.5))
        icon:setPosition(ccp(loc[k][1], loc[k][2]))
        centernode:addChild(icon)

        local numLb=GetTTFLabel(FormatNumber(v.num),22)
        numLb:setPosition(ccp(loc[k][1], loc[k][2] - 15))
        centernode:addChild(numLb)
        local nownum = 0
        if v.type == "tenderTech" then
            nownum =  tenderTechVoApi[v.key]
        elseif v.type == "ten" and v.eType == "exp" then
            nownum = tenderVoApi:getExp()
        else 
            nownum = tenderVoApi:getMaterialNum(v.key)
        end
        if nownum < v.num then
            isAllEnough = false
            numLb:setColor(ccc3(249, 78, 65))
        end
    end
    
    local function upgrateCallBack()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        if SizeOfTable(tenderTechVoApi.queue) >=4 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("tenderTech_no_quence"),30)
            do return end 
        end
        if isAllEnough == false then  
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("tenderTech_produce_notenough"),30)
            do return end
        end
        if(otherGuideMgr.isGuiding and otherGuideMgr.curStep)then
            if otherGuideMgr.curStep==146 then
                otherGuideMgr:toNextStep()
            end
        end
        local function realSwitchSubTab(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true and sData.data.tendertech then
                tenderTechVoApi:formatData(sData.data.tendertech)
                centernode:setVisible(false)
                local ciricle1 = G_addSp(self.topBg, ccp(self.topBg:getContentSize().width / 2, self.topBg:getContentSize().height / 2), "tenderTech_huan_1.png", {anchorCcp=ccp(0.5,0.5)})
                
                local ciricle2 = G_addSp(self.topBg, ccp(self.topBg:getContentSize().width / 2, self.topBg:getContentSize().height / 2), "tenderTech_huan_2.png", {anchorCcp=ccp(0.5,0.5)})
                local ciricle3 = G_addSp(self.topBg, ccp(self.topBg:getContentSize().width / 2, self.topBg:getContentSize().height / 2), "tenderTech_huan_3.png", {anchorCcp=ccp(0.5,0.5)})
                local ciricle4 = G_addSp(self.topBg, ccp(self.topBg:getContentSize().width / 2, self.topBg:getContentSize().height / 2), "tenderTech_huan_4.png", {anchorCcp=ccp(0.5,0.5)})
                ciricle1:runAction(CCRotateTo:create(3, -720))
                ciricle3:runAction(CCRotateTo:create(3, 1080))
                ciricle2:runAction(CCRotateTo:create(3, 720))
                local function addBigEff()
                    G_addOneEff(self.topBg, ccp(self.topBg:getContentSize().width / 2, self.topBg:getContentSize().height / 2), 10, "tenderTech_producbegin_", {isOne = true, delay = 0.1, scale = 1, childNum=1,  isblend=false})
                end
                local function addSmallEff()
                    local i = SizeOfTable(tenderTechVoApi.queue)
                    G_addOneEff(self.bottomBg, ccp(130 * (i), self.bottomBg:getContentSize().height  - 120), 10, "tenderTech_producbegin_", {isOne = true, delay = 0.1, scale = 1, childNum=4,  isblend=false})
                end
                local function refreshCallBack()
                    self.bottomBg:removeAllChildrenWithCleanup(true)
                    self:addBottom()
                    self.topBg:removeAllChildrenWithCleanup(true)
                    self:addTop() 
                end
                local delay1= CCDelayTime:create(3)
                local callFuncn1=CCCallFuncN:create(addBigEff)
                local delay2= CCDelayTime:create(1)
                local callFuncn2=CCCallFuncN:create(addSmallEff)
                local delay3= CCDelayTime:create(1)
                local callFuncn3=CCCallFuncN:create(refreshCallBack)
                local acArr1=CCArray:create()
                acArr1:addObject(delay1)
                acArr1:addObject(callFuncn1)
                acArr1:addObject(delay2)
                acArr1:addObject(callFuncn2)
                acArr1:addObject(delay3)
                acArr1:addObject(callFuncn3)
                local seq1=CCSequence:create(acArr1)
                self.topBg:runAction(seq1)
            end
        end
        socketHelper:tenderTech_produce(realSwitchSubTab,  "p"..self.selectPropNum)
    end
    G_addBtn(centernode, self.layerNum, ccp(centernode:getContentSize().width/2, 20), getlocal("tendertech_produce"), "tenderTech_upgrade_btn.png", "tenderTech_upgrade_btn.png", upgrateCallBack, {anchorCcp=ccp(0.5,1), tag=0, childNum=2, touchNum = 15})  
end

function  tenderTechDialogTab2:addBottom()
    local bottomNode =  G_addSp_noPlist(self.bottomBg, "public/tender/tenderTech_bg2_tab2.jpg", ccp(self.bottomBg:getContentSize().width*0.5, self.bottomBg:getContentSize().height*0.5), {anchorCcp=ccp(0.5,0.5), childNum=2})
    local toplb = G_addWrapLb(bottomNode, ccp(bottomNode:getContentSize().width/2, bottomNode:getContentSize().height - 20), getlocal("tenderTech_select_tool"), G_getLS(20,16), 250, {anchorCcp=ccp(0.5,0.5), childNum=1})
    toplb:setHorizontalAlignment(kCCTextAlignmentCenter)
    -- 添加三个没用的箭头
    for i= 1, 3 do
        local postb = {195, 325, 455}
        G_addSp(bottomNode, ccp(postb[i], bottomNode:getContentSize().height  - 120), "tenderTech_arrow_ye.png", {anchorCcp=ccp(0.5,0.5)})
    end
    for k,v in pairs(self.allTimeLb) do
        self.allTimeLb[k]=nil
    end
    --- 添加四个生产位 
    for i= 1, 4 do
        local bgsp = G_addSp(bottomNode, ccp(130 * (i), bottomNode:getContentSize().height  - 120), "tenderTech_produce_pos"..i..".png", {anchorCcp=ccp(0.5,0.5)})
        if i <= SizeOfTable(tenderTechVoApi.queue) then
            G_addSp(bottomNode, ccp(130 * (i), bottomNode:getContentSize().height  - 120), "tenderTech_propbg.png", {anchorCcp=ccp(0.5,0.5)})
            if base.serverTime >= tenderTechVoApi.queue[i].et then
                G_addSp(bottomNode, ccp(130 * (i), bottomNode:getContentSize().height  - 120), "tenderTech_proselect.png", {anchorCcp=ccp(0.5,0.5)})
                local function recieveCallBack()
                    if G_checkClickEnable()==false then
                        do
                            return
                        end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end
                    local function realSwitchSubTab(fn, data)
                        local ret, sData = base:checkServerData(data)
                        if ret == true and sData.data.tendertech then
                            tenderTechVoApi:formatData(sData.data.tendertech)
                            self.bottomBg:removeAllChildrenWithCleanup(true)
                            self:addBottom()
                        end
                        if ret == true and sData.data.reward then
                            FormatItem2(sData.data.reward, false, true)
                        end
                    end
                    socketHelper:tenderTech_getReward(realSwitchSubTab,  i, nil)
                end
                G_addSp(bottomNode, ccp(130 * (i), bottomNode:getContentSize().height  - 120), "tenderTech_prop_"..tenderTechVoApi.queue[i].i..".png", {scale = 0.7, childNum = 2,layerNum = 1, touchNum = 90, anchorCcp=ccp(0.5,0.5), callFun = recieveCallBack})
                local tiplb = G_addWrapLb(bottomNode, ccp(130 * (i), bottomNode:getContentSize().height  - 180), getlocal("tenderTech_can_recieve"), G_getLS(18,14), 120, {anchorCcp=ccp(0.5,1), childNum=1})
                tiplb:setHorizontalAlignment(kCCTextAlignmentCenter)
            elseif base.serverTime < tenderTechVoApi.queue[i].st then
                local tiplb = G_addWrapLb(bottomNode, ccp(130 * (i), bottomNode:getContentSize().height  - 180), getlocal("tenderTech_wait_produce"), G_getLS(18,14), 120, {anchorCcp=ccp(0.5,1), childNum=1})
                tiplb:setHorizontalAlignment(kCCTextAlignmentCenter)
                G_addSp(bottomNode, ccp(130 * (i), bottomNode:getContentSize().height  - 120), "tenderTech_prop_"..tenderTechVoApi.queue[i].i..".png", {scale = 0.7, childNum = 2,anchorCcp=ccp(0.5,0.5)})
                local function deleQuence()
                    if G_checkClickEnable()==false then
                        do
                            return
                        end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end
                    local function sureCallBack() 
                        local function realSwitchSubTab(fn, data)
                            local ret, sData = base:checkServerData(data)
                            if ret == true and sData.data.tendertech then
                                tenderTechVoApi:formatData(sData.data.tendertech)
                                self.bottomBg:removeAllChildrenWithCleanup(true)
                                self:addBottom()
                            end
                        end
                        socketHelper:tenderTech_cancelproduce(realSwitchSubTab,  i, nil)
                    end
                    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sureCallBack,getlocal("dialog_title_prompt"),getlocal("tenderTech_sure_cancel"),nil,self.layerNum+10)
                end
                G_addSp(bottomNode, ccp(130 * (i) + 30, bottomNode:getContentSize().height  - 90), "tenderTech_propdel.png", {childNum = 2,layerNum = 1, touchNum = 90, anchorCcp=ccp(0.5,0.5), callFun = deleQuence})
            elseif base.serverTime >= tenderTechVoApi.queue[i].st and base.serverTime <  tenderTechVoApi.queue[i].et then
                G_addSp(bottomNode, ccp(130 * (i), bottomNode:getContentSize().height  - 120), "tenderTech_prop_"..tenderTechVoApi.queue[i].i..".png", {scale = 0.7, childNum = 2,anchorCcp=ccp(0.5,0.5)})
                local time =  tenderTechVoApi.queue[i].et - base.serverTime
                self.allTimeLb[i] = G_addWrapLb(bottomNode, ccp(130 * (i), bottomNode:getContentSize().height  - 180), getlocal(GetTimeStrForFleetSlot(time)), G_getLS(18,14), 120, {anchorCcp=ccp(0.5,1), childNum=1})  
                self.allTimeLb[i]:setHorizontalAlignment(kCCTextAlignmentCenter)
                local function deleQuence()
                    if G_checkClickEnable()==false then
                        do
                            return
                        end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end
                    local function sureCallBack()   
                        local function realSwitchSubTab(fn, data)
                            local ret, sData = base:checkServerData(data)
                            if ret == true and sData.data.tendertech then
                                tenderTechVoApi:formatData(sData.data.tendertech)
                                self.bottomBg:removeAllChildrenWithCleanup(true)
                                self:addBottom()
                            end
                        end
                        socketHelper:tenderTech_cancelproduce(realSwitchSubTab,  i, nil)
                    end
                    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sureCallBack,getlocal("dialog_title_prompt"),getlocal("tenderTech_sure_cancel"),nil,self.layerNum+10)
                end
                G_addSp(bottomNode, ccp(130 * (i) + 30, bottomNode:getContentSize().height  - 90), "tenderTech_propdel.png", {childNum = 2,layerNum = 1, touchNum = 90, anchorCcp=ccp(0.5,0.5), callFun = deleQuence})
                G_addOneEff(bottomNode, ccp(130 * (i), bottomNode:getContentSize().height  - 120), 10, "tenderTech_producelight_", {delay = 0.1, scale = 1, childNum=1,  isblend=false})
            end
        end
    end

    -- 一键领取
    local function reciveCallBack()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        if tenderTechVoApi:getIsHaveCanRecieve() == false then  
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("tenderTech_produce_cantRecieve"),30)
            do return end
        end
        local function realSwitchSubTab(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true and sData.data.tendertech then
                tenderTechVoApi:formatData(sData.data.tendertech)
                self.bottomBg:removeAllChildrenWithCleanup(true)
                self:addBottom()
            end
            if ret == true and sData.data.reward  then
                FormatItem2(sData.data.reward, false, true)
            end
        end
        socketHelper:tenderTech_getReward(realSwitchSubTab,  nil, 1)
    end
    local recivebtn, receiveMenu = G_addBtn(bottomNode, self.layerNum, ccp(bottomNode:getContentSize().width/2, bottomNode:getContentSize().height - 240), getlocal("tendertech_recieveAll"), "tenderTech_btn_bl.png", "tenderTech_btn_bl.png", reciveCallBack, {anchorCcp=ccp(0.5,1), tag=0, childNum=2, touchNum = 15})
    
    -- 补给科技进化活动的加速buff
	local acVo = activityVoApi:getActivityVo("kjjh")
	if acVo and activityVoApi:isStart(acVo) == true then
        receiveMenu:setPositionX(bottomNode:getContentSize().width/2 + 125)
        -- 加速按钮
        local function speedUpCallBack()
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            local function callback()
                self:speedUp()
            end
            acBjkjjhVoApi:requestInitData(callback)    
        end
        local speedUpBtn, speedUpMenu = G_addBtn(bottomNode, self.layerNum, ccp(bottomNode:getContentSize().width/2 - 125, bottomNode:getContentSize().height - 240), getlocal("accelerateBuild"), "newUI_btn2.png", "newUI_btn2.png", speedUpCallBack, {anchorCcp=ccp(0.5,1), tag=0, childNum=2, touchNum = 15})
    end
end

-- 使用道具加速研究的逻辑
function tenderTechDialogTab2:speedUp(showData, curLevel)
    local queueId -- 需要加速的是那个队列

    for k, v in pairs(tenderTechVoApi.queue) do
        if base.serverTime >= v.st and base.serverTime < v.et then
            queueId = k
            do break end
        end
    end

    -- 没有需要加速的队列
    if SizeOfTable(tenderTechVoApi.queue) <= 0 or queueId == nil then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_kjjh_lb_noQueue"),30)
        do return end
    end

    allianceDomainVoApi:showSpeedUpSmallDialog(self.layerNum+1,9,queueId,function()end)
end

function tenderTechDialogTab2:tick()
    for k,v in pairs(self.allTimeLb) do
        local time =  tenderTechVoApi.queue[k].et - base.serverTime
        if self.allTimeLb[k] and tolua.cast(self.allTimeLb[k],"CCLabelTTF") then
            if time > 0 then
                self.allTimeLb[k]:setString(getlocal(GetTimeStrForFleetSlot(time)))
            else
                local function realSwitchSubTab(fn, data)
                    local ret, sData = base:checkServerData(data)
                    if ret == true and sData.data.tendertech then
                        tenderTechVoApi:formatData(sData.data.tendertech)
                        self.bottomBg:removeAllChildrenWithCleanup(true)
                        self:addBottom()
                    end
                end
                socketHelper:tenderTech_refresh(realSwitchSubTab)
                -- self.allTimeLb[k]:setString(getlocal("tenderTech_can_recieve"))
            end
        end 
    end

end

function tenderTechDialogTab2:dispose()
    for k,v in pairs(self.allpropSp) do
        self.allpropSp[k]=nil
    end
    self.allpropSp=nil

    for k,v in pairs(self.allselSp) do
        self.allselSp[k]=nil
    end
    self.allselSp=nil
	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer = nil
	end
	self = nil
end
