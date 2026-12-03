acQgjzTab2_v6=commonDialog:new()

function acQgjzTab2_v6:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function acQgjzTab2_v6:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acQgjzTab2_v6:initTableView()
    local vo=acQgjzVoApi:getAcVo()
    self.verStr = ""
    self.wordVerStr = ""
    if vo and vo.appear >= 2 then
        self.verStr = "_v"..vo.appear
        self.wordVerStr = "_v"..vo.appear
        if vo.appear == 6 then -- 复用 version == 5 的文字
            self.wordVerStr = "_v5"
        end
    end

    -- banner
    local backSprie = G_addSp_noPlist(self.bgLayer, "public/acQgjz/ac_qgjz_banner"..self.verStr..".png", ccp(G_SW/2, G_SH-80), {anchorCcp=ccp(0.5, 1), childNum=0})
    local botBg = G_addSp_noPlist(self.bgLayer,"public/acQgjz/ac_qgjz_botBg"..self.verStr..".png",ccp(G_SW/2, G_SH-640),{anchorCcp=ccp(0.5, 1), childNum=0})

    -- 时间、i
    local sy=G_SH-185
    local fontSize = G_getLS(20, 18)

    local timeStr1 = ""
	if vo then
		timeStr1=activityVoApi:getActivityTimeStr(vo.st, vo.et)
	end

    local timeLabel1 = G_addLb(self.bgLayer, ccp(G_SW/2, sy), getlocal("activity_timeLabel"), fontSize, {anchorCcp=ccp(0.5, 0),childNum=12,fColor=G_subTitleColor})
    local timeLabel2 = G_addLb(self.bgLayer, ccp(G_SW/2, sy), timeStr1, fontSize, {anchorCcp=ccp(0.5, 1),childNum=12})
    
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW - 31, sy), 4, "ac_qgjz_tab2_info", {paramTb={nil, nil, vo.scoreGet}, childNum=12, anchorCcp=ccp(0.5, 0.5), strKeyTb={"ac_qgjz_tab2_info1"..self.wordVerStr, nil, "ac_qgjz_tab2_info3"..self.wordVerStr, "ac_qgjz_tab2_info4"..self.wordVerStr}})

    -- 描述
    local desStr = getlocal("ac_qgjz_tab2_desc"..self.wordVerStr,{vo.announceNum})
    local desX, descY = 320, G_getH(backSprie)-270
    local desW, descH = 290, 75

    local desLabel = G_addLabelView(backSprie, self.layerNum, ccp(desX, descY), CCSizeMake(desW, descH), desStr, {fontsize=G_getLS(20,16), childNum=5, lbType="left"})


    local tvY = 0
    self.tvH = G_SH-410-tvY
    local function callBack(...)
      return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW, self.tvH),nil)
    self.tv:setPosition(0, tvY)
    self.bgLayer:addChild(self.tv, 3)

    self:updateUI()
end

function acQgjzTab2_v6:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return 1
  elseif fn=="tableCellSizeForIndex" then
    local tmpSize = CCSizeMake(600,self.tvH)
    return  tmpSize
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    self:initTwo(cell)
    self:initPro(cell)
    self:initBottom(cell)
    
    return cell
  elseif fn=="ccTouchBegan" then
    self.isMoved=false
    return true
  elseif fn=="ccTouchMoved" then
    self.isMoved=true
  elseif fn=="ccTouchEnded"  then
  end
end

-- 拥有和收到的活动代币
function acQgjzTab2_v6:initTwo(cell)
    local vo=acQgjzVoApi:getAcVo()

    local fontSize = G_getLS(20, 18)
    local titleStr1Tb = {getlocal("ac_qgjz_lb2"), getlocal("ac_qgjz_lb3")}
    local titleStr2Tb = {getlocal("ac_qgjz_lb1", {vo.rose}), getlocal("ac_qgjz_lb31", {vo.get})}
    local btnStrTb = {getlocal("ac_qgjz_lb4"), getlocal("ac_qgjz_lb5")}
    for i = 1, 2, 1 do
        local cellBg = G_addSp(cell,ccp(G_SW/2, self.tvH-(i-1)*115),"ac_qgjz_giveBg"..self.verStr..".png",{anchorCcp=ccp(0.5, 1),noTouch=true})

        local title1Lb = G_addLb(cellBg, ccp(10, G_getH(cellBg)-18), titleStr1Tb[i], fontSize, {anchorCcp=ccp(0, 0.5),childNum=1})
        local title2Lb = G_addLb(cellBg, ccp(title1Lb:getPositionX()+G_getW(title1Lb)+30, title1Lb:getPositionY()), titleStr2Tb[i], fontSize, {anchorCcp=ccp(0, 0.5),childNum=1,fColor=ccc3(249, 169, 98)})
        local icon = G_addSp(cellBg,ccp(title2Lb:getPositionX()+G_getW(title2Lb)+2, title1Lb:getPositionY()),"ac_qgjz_flower_v"..vo.appear..".png",{anchorCcp=ccp(0, 0.5),scale=0.4,noTouch=true})

        local dataTb
        if i == 1 then
            dataTb = vo.giverd
        elseif i == 2 then
            dataTb = vo.getrd
        end

        local function btnHandler(tag, obj)
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            if tag == 1 then -- 选择赠送
                local vo=acQgjzVoApi:getAcVo()
                local teamTb,friendTb=acQgjzVoApi:getSendList()
                
                if #teamTb<1 and #friendTb<1 then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_qgjz_lb28"),30)
                else
                    self:showSendPanel()
                end
            elseif tag == 2 then -- 互赠记录
                local function getRawardCallback(fn,data)
                    local ret,sData = base:checkServerData(data)
                    if ret==true then
                        if sData and sData.data and sData.data.qgjz then
                            acQgjzVoApi:updata(sData.data.qgjz)
                        end
                        local log1=sData.data.report
                        local log2=sData.data.report2
                        if #log1<1 and #log2<1 then
                            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_qgjz_lb29"),30)
                        else
                            self:showLogPanel(log1,log2)
                        end
                    end
                end
                socketHelper:qgjz_getReportLog(getRawardCallback)
            end

        end

        for ii = 1, 2, 1 do -- 两条数据展示
            if dataTb[ii] then
                local nameLb = G_addLb(cellBg, ccp(22, G_getH(cellBg)-58-(ii-1)*30), getlocal("ac_qgjz_lb8",{dataTb[ii][2],dataTb[ii][4]}), fontSize, {anchorCcp=ccp(0, 0.5),childNum=1})

                if i == 1 then -- 赠送
                    local function quickGiveFun(a,b,tag)
                        self:showSendPanel_quick(dataTb[tag][2],dataTb[tag][1])
                    end
                    local giveLb = G_addLb(cellBg, ccp(420, nameLb:getPositionY()), getlocal("ac_qgjz_lb6"), fontSize, {anchorCcp=ccp(1, 0.5),childNum=1,fColor=G_ColorGreenNew})

                    local touchBg = G_addScale9Sp(cellBg, ccp(giveLb:getPositionX(), giveLb:getPositionY()), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(G_getW(giveLb), G_getH(giveLb)), {anchorCcp=ccp(1,0.5), layerNum=self.layerNum, touchNum=2, callFun=quickGiveFun, tag=ii} )
                    touchBg:setOpacity(0)
                    
                elseif i == 2 then -- 收到
                    local function quickGive2Fun(a,b,tag)
                        self:showSendPanel_quick(dataTb[tag][2],dataTb[tag][1])
                    end
                    local giveLb = G_addLb(cellBg, ccp(420, nameLb:getPositionY()), getlocal("ac_qgjz_lb7"), fontSize, {anchorCcp=ccp(1, 0.5),childNum=1,fColor=G_ColorGreenNew})

                    local touchBg = G_addScale9Sp(cellBg, ccp(giveLb:getPositionX(), giveLb:getPositionY()), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(G_getW(giveLb), G_getH(giveLb)), {anchorCcp=ccp(1,0.5), layerNum=self.layerNum, touchNum=2, callFun=quickGive2Fun, tag=ii} )
                    touchBg:setOpacity(0)
                end

            end
        end
        local funcBtn = G_addBtn(cellBg, self.layerNum, ccp(540, G_getH(cellBg)-70), btnStrTb[i], "newUI_btn5.png", "newUI_btn5.png", btnHandler, {anchorCcp=ccp(0.5,0.5), tag=i, touchNum=2, scale=0.8, fsize=G_getLS(20, 18)/0.8})
    end
end

-- 宝箱进度条
function acQgjzTab2_v6:initPro(cell)
    local vo=acQgjzVoApi:getAcVo()
    local fontsize = G_getLS(20,18)

    local descLb = G_addWrapLb(cell, ccp(30, self.tvH-255), getlocal("ac_qgjz_lb9_v4",{vo.scoreGet[1],vo.scoreGet[2]}), fontsize, 390, {anchorCcp=ccp(0, 0.5),lbType="left"})
    local fenLb = G_addWrapLb(cell, ccp(G_SW-30, descLb:getPositionY()), getlocal("ac_qgjz_lb10",{vo.score}), fontsize, 200, {anchorCcp=ccp(1, 0.5),lbType="right", fColor=ccc3(249, 169, 98)})

    local proSy=descLb:getPositionY()-G_getH(descLb)/2-34

    -- 进度条
    AddProgramTimer(cell, ccp(G_SW/2, proSy), 101, 102, "", "ac_qgjz_proBg_v6.png", "ac_qgjz_pro_v6.png", 103)
    local timerSprite = tolua.cast(cell:getChildByTag(101), "CCProgressTimer")

    local proW = G_getW(timerSprite)
    local len=#vo.scoreStep
    local midW=proW/len
    local maxNum=vo.scoreStep[len]
    local proNum=0

    local numBgY = proSy - 21
    local numBg = G_addSp(cell,ccp(70, numBgY),"ac_qgjz_scoreBg"..self.verStr..".png",{anchorCcp=ccp(1, 0.5),noTouch=true})
    local numLb = G_addLb(numBg, ccp(G_getW(numBg)/2, G_getH(numBg)/2), "0", fontsize, {anchorCcp=ccp(0.5, 0.5),childNum=1})
    -- 进度条宝箱
    local function clkFun(a,b,tag)
        if vo.step[tag]==1 then
            local function getRawardCallback(fn,data)
                local ret,sData = base:checkServerData(data)
                if ret==true then
                    if sData and sData.data and sData.data.qgjz then
                        acQgjzVoApi:updata(sData.data.qgjz)
                    end
                    local recordPoint=self.tv:getRecordPoint()
                    self.tv:reloadData()
                    self.tv:recoverToRecordPoint(recordPoint)
                    FormatItem2(sData.data.qgjz.r,true,true)

                    G_dadian2("ac_qgjz_e"..tag,1)
                end
            end
            socketHelper:qgjz_sreward(tag,getRawardCallback)
        else
            local function confirm()
            end
            local ptb = {
                showProNum = true,
                okBtnStr = getlocal("confirm"),
                btnPicTb = {"newUI_btn5.png","newUI_btn5.png"},
                okFunc = confirm,
            }
            G_showReward6(self.layerNum+1, CCSizeMake(540, 400), "", vo.stepGift[tag].r, getlocal("ac_jjhd_award"), nil ,ptb)
        end
    end

    for k,v in pairs(vo.scoreStep) do
        local sx=40+k*midW

        local giftSp = G_addSp(cell,ccp(sx-50, proSy),"ac_qgjz_box.png",{anchorCcp=ccp(0.5, 0.5), layerNum=self.layerNum, touchNum=2, callFun=clkFun, tag=k, childNum=2})
        giftSp:setOpacity(255)
        if vo.step[k]==2 then
            giftSp:setOpacity(0)

            G_addSp(cell,ccp(sx-50, proSy),"ac_qgjz_boxOpen.png",{anchorCcp=ccp(0.5, 0.5), noTouch=true, childNum=3})
        elseif vo.step[k]==0 then
            giftSp:setColor(ccc3(100,100,100))
        else
            giftSp:setColor(ccc3(255,255,255))
            G_addSp(cell,ccp(sx-30,proSy+20),"newNumBg.png",{anchorCcp=ccp(0.5,0.5),noTouch=true})
        end

        local numBg = G_addSp(cell,ccp(giftSp:getPositionX()+G_getW(giftSp)/2, numBgY),"ac_qgjz_scoreBg"..self.verStr..".png",{anchorCcp=ccp(1, 0.5),noTouch=true,childNum=3})
        local numLb = G_addLb(numBg, ccp(G_getW(numBg)/2, G_getH(numBg)/2), FormatNumber(v), fontsize, {anchorCcp=ccp(0.5, 0.5),childNum=1})
    end

    for k2,v2 in pairs(vo.scoreStep) do
        if vo.score>=v2 then
            proNum=math.min(100,proNum+midW/proW*100)
            timerSprite:setPercentage(proNum)
        else
            local preNum=vo.scoreStep[k2-1] and vo.scoreStep[k2-1] or 0
            proNum=proNum+(vo.score-preNum)/(v2-preNum)*midW/proW*100
            timerSprite:setPercentage(proNum)
            return
        end
    end
end

function acQgjzTab2_v6:initBottom(cell)
    local vo=acQgjzVoApi:getAcVo()

    local titleStrTb = {getlocal("ac_qgjz_rewardGive"), getlocal("ac_qgjz_rewardReceive")}

    for i = 1, 2, 1 do
        local itemBg = G_addSp(cell,ccp(14+(i-1)*305, self.tvH-350),"ac_qgjz_receiveBg"..self.verStr..".png",{anchorCcp=ccp(0, 1),noTouch=true,childNum=3})
        local bgW=G_getW(itemBg)
        local bgH=G_getH(itemBg)

        -- 标题
        local titleY = G_getH(itemBg) - 22
        local titleFlag = G_addSp(itemBg,ccp(15, titleY),"ac_qgjz_lbFlag.png",{anchorCcp=ccp(0.5, 0.5),noTouch=true,childNum=1})
        local titleLb = G_addLb(itemBg, ccp(titleFlag:getPositionX()+G_getW(titleFlag)/2+5, titleY), titleStrTb[i], G_getLS(20, 18), {anchorCcp=ccp(0, 0.5),childNum=1,fColor=ccc3(255, 227, 122)})

        -- 图标
        local iconX, iconY = 65, G_getH(itemBg) - 90
        local iconW = 90
        local item = i == 1 and FormatItem(vo.giveGift)[1] or FormatItem(vo.getGift)[1]
        G_addItem(itemBg, self.layerNum, ccp(iconX, iconY), iconW, item, {anchorCcp = ccp(0.5,0.5),isShowNum=true,touchNum=2,showFdj=true,layerNum=self.layerNum})
        -- 描述
        local hasNum = i == 1 and vo.give or vo.get
        local maxNum = vo.needNum[i]
        local drawEdNum=vo.rd[i]
        local descStr = ""
        if i == 1 then
            descStr = getlocal("ac_qgjz_lb11"..self.wordVerStr,{hasNum%maxNum,maxNum,item.name,item.num})
        elseif i == 2 then
            descStr = getlocal("ac_qgjz_lb12"..self.wordVerStr,{hasNum%maxNum,maxNum,item.name,item.num})
        end
        G_addWrapLb(itemBg, ccp(iconX+iconW/2+15, iconY+iconW/2-2), descStr, G_getLS(20, 18), 165, {anchorCcp=ccp(0, 1),lbType="left"})
        -- 按钮
        local function btnTouch(tag, obj)
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            local acVo = acQgjzVoApi:getAcVo()
            local hN = tag == 1 and acVo.give or acVo.get
            local dN = acVo.rd[tag]
            local mN = acVo.needNum[tag]

            local canDrawN = math.floor((hN-dN*mN)/mN)
            local function getRawardCallback(fn,data)
                local ret,sData = base:checkServerData(data)
                if ret==true then
                    if sData and sData.data and sData.data.qgjz then
                        acQgjzVoApi:updata(sData.data.qgjz)
                    end
                    local recordPoint=self.tv:getRecordPoint()
                    self.tv:reloadData()
                    self.tv:recoverToRecordPoint(recordPoint)
                    FormatItem2(sData.data.qgjz.r,true,true)
                    G_dadian2("ac_qgjz_c"..tag,canDrawN)
                end
            end
            socketHelper:qgjz_greward(canDrawN,tag,getRawardCallback)
        end
        local canDrawNum = math.floor((hasNum-drawEdNum*maxNum)/maxNum)
        local btnScale = (G_getW(itemBg)-10)/319
        local funcBtn = G_addBtn(itemBg, self.layerNum, ccp(G_getW(itemBg)/2, 0), getlocal("ac_allianceshare_lab4",{canDrawNum}), "ac_qgjz_btnGet"..self.verStr..".png", "ac_qgjz_btnGet"..self.verStr..".png", btnTouch, {anchorCcp=ccp(0.5,0), tag=i, touchNum=2, scale=btnScale, fsize=G_getLS(20, 18)/btnScale})
        if canDrawNum<1 then
            funcBtn:setEnabled(false)
        end
    end
end

-- 赠送记录
function acQgjzTab2_v6:showLogPanel(log1,log2)
    local function aSendFun(sendName,sendUid)
        self:showSendPanel_quick(sendName,sendUid)
    end
    acQgjzVoApi:showSendLogSD(self.layerNum+1,aSendFun,log1,log2)
end

function acQgjzTab2_v6:showSendPanel()
    local vo=acQgjzVoApi:getAcVo()
    if vo.rose<1 then
        local item1=FormatItem(vo.itemNeed)[1]   
        local tipStr = getlocal("ac_gpsj_lb8", {item1.name})
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tipStr,30)
        return 
    end

    local function callBack(sendName,sendUid,selectNum)
        self:showSendPanel_quick(sendName,sendUid,selectNum)
    end
    acQgjzVoApi:showSendSD(self.layerNum+1, callBack)
end

function acQgjzTab2_v6:showSendPanel_quick(sendName,sendUid,selNum)
    local vo=acQgjzVoApi:getAcVo()
    if vo.rose<1 then
        local item1=FormatItem(vo.itemNeed)[1]   
        local tipStr = getlocal("ac_gpsj_lb8", {item1.name})
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tipStr,30)
        return 
    end

    local function selectCallBack(selectNum)
        local function getRawardCallback(fn,data)
            local ret,sData = base:checkServerData(data)
            if ret==true then
                if sData and sData.data and sData.data.qgjz then
                    acQgjzVoApi:updata(sData.data.qgjz)
                end
                local recordPoint=self.tv:getRecordPoint()
                self.tv:reloadData()
                self.tv:recoverToRecordPoint(recordPoint)
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_qgjz_lb21"),30)

                G_dadian2("ac_qgjz_b1",1)
                G_dadian2("ac_qgjz_b2", selectNum)

                if selectNum>=vo.announceNum then
                    G_dadian2("ac_qgjz_d",1)

                    --发送聊天公告
                    local keyStr = "ac_qgjz_lb32"..self.wordVerStr
                    local msg={key=keyStr,param={playerVoApi:getPlayerName(),sendName,selectNum}}
                    chatVoApi:sendSystemMessage(msg)
                    msg.loopc=3
                    chatVoApi:sendUpdateMessage(1041,msg)
                end
            end
        end
        if sendUid==nil then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_qgjz_lb33"),30)
        end
        socketHelper:qgjz_give(selectNum,sendUid,getRawardCallback)
    end
    if selNum == nil then
        acQgjzVoApi:showQuickSendSD(self.layerNum+1, selectCallBack, sendName,sendUid)
    else
        selectCallBack(selNum)
    end
end

function acQgjzTab2_v6:updateUI()
    local acVo = acQgjzVoApi:getAcVo()
    if acVo ~= nil then
        if self.tv then
            local recordPoint=self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)
        end
    end
end

function acQgjzTab2_v6:dispose()
end