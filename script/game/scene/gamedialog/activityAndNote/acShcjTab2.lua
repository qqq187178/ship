acShcjTab2 = {}

function acShcjTab2:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function acShcjTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self:initTableView()
    return self.bgLayer
end

function acShcjTab2:initTableView()
    local vo = acShcjVoApi:getAcVo()
    local cfg = acShcjVoApi:getCfg()

    G_addSp_noPlist(self.bgLayer,"public/acShcj/acShcj_banner2.jpg",ccp(320,G_SH-80),{anchorCcp=ccp(0.5,1),layerNum=self.layerNum,touchNum=4})
    
    G_addOneEff(self.bgLayer,ccp(320,G_SH-140),10,"acShcj_bannerEff",{anchorCcp=ccp(0.5,1),scale=2,blendInfo={GL_SRC_ALPHA,GL_ONE}})
    local timeStr = activityVoApi:getActivityTimeStr(vo.st,vo.et)
    G_addLb(self.bgLayer,ccp(G_SW/2,G_SH-160),getlocal("activity_timeLabel"),20,{anchorCcp=ccp(0.5,1)})
    self.timeLb = G_addLb(self.bgLayer,ccp(G_SW/2,G_SH-180),timeStr,20,{anchorCcp=ccp(0.5,1)})

    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-50, G_SH-180), 4, "ac_shcj_info",{anchorCcp=ccp(0.5,0.5),layerNum=self.layerNum,touchNum=5})

    G_addSp(self.bgLayer,ccp(150,G_SH-260),"acShcj_nameBg.png",{anchorCcp=ccp(0.5,0.5)})
    G_addSp(self.bgLayer,ccp(200,G_SH-370),"acShcj_textBg.png",{anchorCcp=ccp(0.5,0.5)})

    G_addLb(self.bgLayer,ccp(150,G_SH-260),getlocal("ac_shcj_boxName"),G_getLS(26,22),{anchorCcp=ccp(0.5,0.5),fColor=G_ColorBlack})
    G_addWrapLb(self.bgLayer,ccp(200,G_SH-370),getlocal("ac_shcj_boxDesc"),G_getLS(20,16),340,{anchorCcp=ccp(0.5,0.5),fColor=G_ColorYellow,lbType="center"})

    local price = cfg.price_CN
    if G_isGermony() then
        price = cfg.price_DE
    end
    local moneyNum,mType = G_getMoneyName(price)

    local buyFunc = function()
        local parStr = ""..(zgmatchCfg.shcj+price-1)
        if G_curPlatName()=="0" then
            ------- 直购测试接口 --------
            local function callBack()
                G_closeAllCommonDialog()
            end
            socketHelper:jzpy_testPay(parStr,callBack)
            ----- 直购测试接口 --------
        else
            G_gotoPay(price,parStr,self.layerNum)
            G_closeAllCommonDialog()
        end
    end
    self.buyBtn = G_addBtn(self.bgLayer,self.layerNum,ccp(520,G_SH-380),moneyNum..mType,"newUI_btn4.png","newUI_btn4.png",buyFunc,{anchorCcp=ccp(0.5,0.5),layerNum=self.layerNum,touchNum=5})
    self.buyed = vo and vo.buyFlag or 0
    if self.buyed > 0 then
        self.buyBtn:setEnabled(false)
    end

    local vipPoint = cfg.vipCN
    if G_isGermony() then
        vipPoint = cfg.vipDE
    end
    G_addSp(self.bgLayer,ccp(540,G_SH-340),"acShcj_vipBg.png",{anchorCcp=ccp(0.5,0.5)})
    G_addSp(self.bgLayer,ccp(500,G_SH-340),"vipPoint.png",{anchorCcp=ccp(0.5,0.5),scale=0.5})
    G_addLb(self.bgLayer,ccp(540,G_SH-340),""..vipPoint,20,{anchorCcp=ccp(0.5,0.5)})

    self.tabBtnList = {}
    self.curTab = 1

    local callfun = function(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local callfun2 = function(isMoved)
        self.isMoved = isMoved
    end
    local lenFunc = function()
        return #cfg.taskList[self.curTab]
    end
    self.tv = G_addTv(self.bgLayer,ccp(7,10),self.layerNum,CCSizeMake(626,G_SH-480),callfun,callfun2,175,10,{anchorCcp=ccp(0,0),getLenFun=lenFunc,touchNum=3})

    self.rpList = {}
    for i=1,4,1 do
        local tabClick = function()
            for k,v in pairs(self.tabBtnList) do
                self.curTab = i
                if k == i then
                    v:setEnabled(false)
                else
                    v:setEnabled(true)
                end
                self.tv:reloadData()
            end
        end
        local tabBtn = CCMenu:create()
        local tabBtnItem
        tabBtnItem = CCMenuItemImage:create("acShcj_tbBtn.png", "acShcj_tbBtn.png","acShcj_tbBtn_on.png")
        tabBtnItem:setPosition(0,0)
        tabBtn:addChild(tabBtnItem)
        tabBtnItem:setAnchorPoint(CCPointMake(0.5,0.5))
        tabBtnItem:registerScriptTapHandler(tabClick)
        local btnstr = "ac_shcj_taskTab"..i
        local btnlb = G_addWrapLb(tabBtnItem, ccp(tabBtnItem:getContentSize().width /2, tabBtnItem:getContentSize().height /2), getlocal(btnstr), G_getLS(22, 18), 175, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
        tabBtn:setPosition(140*i-30,G_SH-440)
        tabBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
        tabBtn:setBSwallowsTouches(true)
        self.tabBtnList[i] = tabBtnItem
        self.bgLayer:addChild(tabBtn)

        self.rpList[i] = G_addSp(tabBtnItem,ccp(130,40),"newNumBg.png",{anchorCcp=ccp(0.5,0.5)})
    end
    self.tabBtnList[1]:setEnabled(false)
    self:updateRp()

    local function refreshEventListener(event,data)
        self:resetTv()
    end
    self.eventListener = refreshEventListener
    eventDispatcher:addEventListener("shcj.resetTv",refreshEventListener)
end

function acShcjTab2:resetTv()
    self.tv:reloadData()
end

function acShcjTab2:updateRp()
    local vo = acShcjVoApi:getAcVo()
	local cfg = acShcjVoApi:getCfg()
	if vo then
		local task = vo.task
		for k,v in pairs(task) do
            self.rpList[k]:setVisible(false)
			for k1,v1 in pairs(v) do
				local taskCfg = cfg.taskList[k][k1]
				if v1[1] >= taskCfg.value1 then
					local flag = vo.buyFlag
					if v1[2] == 0 or (v1[3] == 0 and flag == 1) then
                        self.rpList[k]:setVisible(true)
					end
				end
			end
		end
	end
end

function acShcjTab2:tvHandler(cell,idx,cellH)
    G_addScale9Sp(cell,ccp(310,0),"acShcj_taskBg.png",CCRect(0,0,0,0),CCSizeMake(626,169),{anchorCcp=ccp(0.5,0)})
    G_addSp(cell,ccp(0,cellH-7),"newUI_taskTitleBg.png",{anchorCcp=ccp(0,1)})
    
    local vo = acShcjVoApi:getAcVo()
    local cfg = acShcjVoApi:getCfg()

    local taskCfg = cfg.taskList[self.curTab][idx+1]

    local num1 = vo and vo.task[self.curTab][taskCfg.index][1] or 0--进度
    local num2 = taskCfg.value1--要求目标
    if num1 > num2 then
        num1 = num2
    end
    if num1 < 0 then
        num1 = 0
    end
    local params = {FormatNumber(num1),FormatNumber(num2)}
    local taskName = G_getTaskName(taskCfg.type,params)

    G_addLb(cell,ccp(5,cellH-10),taskName,G_getLS(20,16),{anchorCcp=ccp(0,1)})

    local reward1 = FormatItem(taskCfg.r1)
    local reward2 = FormatItem(taskCfg.r2)

    for k,v in pairs(reward1) do
        G_addItem(cell,self.layerNum,ccp(60+110*(k-1),70),80,v,{anchorCcp=ccp(0.5,0.5),isShowNum=true})
        if num1 >= num2 and vo and vo.task[self.curTab] and vo.task[self.curTab][taskCfg.index][2] == 0 then
            G_addOneEff(cell,ccp(60+110*(k-1),70),10,"acShcj_itemEff",{anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE}})
        end
    end
    for k,v in pairs(reward2) do
        local item = G_addItem(cell,self.layerNum,ccp(200+110*(k-1),70),80,v,{anchorCcp=ccp(0.5,0.5),isShowNum=true})
        if self.buyed == 0 then
            item:setColor(ccc3(100,100,100))
            G_addSp(cell,ccp(200+110*(k-1),70),"acShcj_lock.png",{anchorCcp=ccp(0.5,0.5)})
        else
            if num1 >= num2 and vo and vo.task[self.curTab] and vo.task[self.curTab][taskCfg.index][3] == 0 then
                G_addOneEff(cell,ccp(200+110*(k-1),70),10,"acShcj_itemEff",{anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE}})
            end
        end
    end


    local gotoFunc = function()
        if taskCfg.type == "shcj3" then
            self.parent:tabClick(1)
        else
            G_goToDialog(taskCfg.type, self.layerNum, true)
        end
    end

    local getReward1 = function ()
        local cb = function(fn,data)
            local ret, sData = base:checkServerData(data)
            if ret == true and sData.data.shcj then
                acShcjVoApi:updata(sData.data.shcj)
                if sData.data.shcj.reward then
                    FormatItem2(sData.data.shcj.reward,true,true)
                end
                self.tv:reloadData()
                self.parent:updateRp()
                self:updateRp()
                eventDispatcher:dispatchEvent("cszx.refreshCjj",{})
                G_dadian2("ac_shcj_task1_"..self.curTab.."_"..(idx+1),1)
            end
        end
        socketHelper:shcj_taskReward(self.curTab,idx+1,1,cb)
    end

    local getReward2 = function ()
        if vo.buyFlag == 0 then
            G_showTipsDialog(getlocal("ac_shcj_unlockTip"))
        else
            local cb = function(fn,data)
                local ret, sData = base:checkServerData(data)
                if ret == true and sData.data.shcj then
                    acShcjVoApi:updata(sData.data.shcj)
                    if sData.data.shcj.reward then
                        FormatItem2(sData.data.shcj.reward,true,true)
                    end
                    self.tv:reloadData()
                    self.parent:updateRp()
                    self:updateRp()
                    eventDispatcher:dispatchEvent("shcj.resetBtn",{})
                    G_dadian2("ac_shcj_task2_"..self.curTab.."_"..(idx+1),1)
                end
            end
            socketHelper:shcj_taskReward(self.curTab,idx+1,2,cb)
        end
    end

    local btnStr = getlocal("ac_zjzb_lb8")
    local btnPic = "newUI_btn5.png"
    local btnCallFun = gotoFunc
    local btnEnable = true

    if vo and vo.task[self.curTab] and vo.task[self.curTab][taskCfg.index][3] >= 1 then
        btnStr = getlocal("activity_hadReward")
        btnPic = "newUI_btn6.png"
        btnCallFun = getReward1
        btnEnable = false
    elseif num1 >= num2 then
        if vo and vo.task[self.curTab] and vo.task[self.curTab][taskCfg.index][2] == 0 then
            btnStr = getlocal("ac_activeTask_btnLb")
            btnPic = "newUI_btn6.png"
            btnCallFun = getReward1
            btnEnable = true
        else
            btnStr = getlocal("ac_shcj_jxlq")
            btnPic = "newUI_btn4.png"
            btnCallFun = getReward2
            btnEnable = true
        end
    end
    local taskBtn = G_addBtn(cell, self.layerNum, ccp(600,75), btnStr, btnPic, btnPic, btnCallFun, {anchorCcp=ccp(1,0.5),enabled=btnEnable})
end

function acShcjTab2:dispose()
    eventDispatcher:removeEventListener("shcj.resetTv",self.eventListener)
end