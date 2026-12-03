acSjhx2Tab1 = commonDialog:new()

function acSjhx2Tab1:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self
    self.bgLayer = nil
    self.layerNum = nil

    return nc    
end

function acSjhx2Tab1:init(layerNum,parent)
    -- base:addNeedRefresh(self)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self.curState = 1
    self:initTableView()
    return self.bgLayer
end

function acSjhx2Tab1:initTableView()
    G_addSp(self.bgLayer,ccp(320,G_SH-296),"ac_sjhx2_taskBg.png",{anchorCcp=ccp(0.5,0),childNum=0})
    G_addSp_noPlist(self.bgLayer,"public/acSjhx/ac_sjhx_bg.jpg",ccp(320,G_SH-943),{anchorCcp=ccp(0.5,0)})
    G_addSp(self.bgLayer,ccp(320,0),"ac_sjhx2_buttonBg.png",{anchorCcp=ccp(0.5,0)})
    local vo = acShjx2VoApi:getAcVo()
    local cfg = acShjx2VoApi:getCfg()

    self.buffNode = {}
    self.buffNum = 0
    self.buffList = {}
    for k,v in pairs(cfg.optionalReward2) do
        self.buffNum = self.buffNum + 1
        table.insert(self.buffList,k)
    end
    local comp = function(a,b)
        local a1 = tonumber(string.sub(a,2))
        local b1 = tonumber(string.sub(b,2))
        return a1 < b1
    end
    table.sort(self.buffList,comp)
    for i=1,self.buffNum,1 do
        local buff = CCNode:create()
        buff:setPosition(0,0)
        self.bgLayer:addChild(buff)
        self.buffNode[i] = buff
        G_addSp(self.buffNode[i],ccp(320,G_SH-245),"ac_sjhx2_buffBg2.png",{anchorCcp=ccp(0.5,0.5)})
        G_addSp(self.buffNode[i],ccp(320,G_SH-230),"ac_sjhx2_buff"..i..".png",{anchorCcp=ccp(0.5,0.5)})
        G_addWrapLb(self.buffNode[i],ccp(320,G_SH-320),getlocal("ac_sjhx2_buff_"..self.buffList[i]),G_getLS(20,16),200,{anchorCcp=ccp(0.5,0.5),lbType="center"})
        local left2 = i-2
        if left2 <= 0 then
            left2 = left2+self.buffNum
        end
        local left1 = i-1
        if left1 <= 0 then
            left1 = left1+self.buffNum
        end
        local right2 = i+2
        if right2 > self.buffNum then
            right2 = right2-self.buffNum
        end
        local right1 = i+1
        if right1 > self.buffNum then
            right1 = right1-self.buffNum
        end
        G_addSp(self.buffNode[i],ccp(40,G_SH-230),"ac_sjhx2_buffBg1.png",{anchorCcp=ccp(0.5,0.5)})
        G_addSp(self.buffNode[i],ccp(40,G_SH-230),"ac_sjhx2_buff"..left2..".png",{anchorCcp=ccp(0.5,0.5),scale=0.9})
        G_addSp(self.buffNode[i],ccp(180,G_SH-230),"ac_sjhx2_buffBg1.png",{anchorCcp=ccp(0.5,0.5)})
        G_addSp(self.buffNode[i],ccp(180,G_SH-230),"ac_sjhx2_buff"..left1..".png",{anchorCcp=ccp(0.5,0.5),scale=0.9})
        G_addSp(self.buffNode[i],ccp(600,G_SH-230),"ac_sjhx2_buffBg1.png",{anchorCcp=ccp(0.5,0.5)})
        G_addSp(self.buffNode[i],ccp(600,G_SH-230),"ac_sjhx2_buff"..right2..".png",{anchorCcp=ccp(0.5,0.5),scale=0.9})
        G_addSp(self.buffNode[i],ccp(460,G_SH-230),"ac_sjhx2_buffBg1.png",{anchorCcp=ccp(0.5,0.5)})
        G_addSp(self.buffNode[i],ccp(460,G_SH-230),"ac_sjhx2_buff"..right1..".png",{anchorCcp=ccp(0.5,0.5),scale=0.9})
    end
    require "luascript/script/componet/pageDialog"
    self.upLayer=pageDialog:new()
    local page=1
    if vo.buffId ~= 0 then
        for k,v in pairs(self.buffList) do
            if v == vo.buffId then
                page = k
                break
            end
        end
    end
    local isShowBg=false
    local isShowPageBtn=false
    self.curBuff = self.buffList[1]
    if vo and vo.buffId ~= 0 then--存储过
        self.curBuff = vo.buffId
    end
    local function onPage(topage)
        -- print("~~~~~~~~~topage: ", topage)
        self.curBuff = self.buffList[topage]
        self:initNums(self.curNumIdx)
        print(self.curBuff)
    end
    local posY = G_VisibleSizeHeight*0.4
    local leftBtnPos=ccp(40,posY)
    local rightBtnPos=ccp(self.bgLayer:getContentSize().width-40,posY)
    local specialTb = {}
    specialTb[1] =false
    specialTb[2] =2
    specialTb[3] ={}
    specialTb[3][1] ="sjhx2"
    specialTb[3][2] =self.buffNum
    specialTb[4] = 0.1
    self.upLayer:create("panelItemBg.png",CCSizeMake(G_VisibleSizeWidth,0),CCRect(20, 20, 10, 10),self.bgLayer,ccp(320,40),self.layerNum,page,self.buffNode,isShowBg,isShowPageBtn,onPage,leftBtnPos,rightBtnPos,nil,nil,nil,nil,nil,specialTb)--iconStr = "sgshop_pic_"..k

    local touchDialog = function()
        do return end
    end
    local touchDialogBg1 = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchDialog);
    touchDialogBg1:setTouchPriority(-(self.layerNum-1)*20-3)
    local rect=CCSizeMake(640,180)
    touchDialogBg1:setContentSize(rect)
    touchDialogBg1:setOpacity(1)
    touchDialogBg1:setPosition(ccp(0,G_SH))
    touchDialogBg1:setAnchorPoint(ccp(0,1))
    self.bgLayer:addChild(touchDialogBg1,1);
    local touchDialogBg2 = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchDialog);
    touchDialogBg2:setTouchPriority(-(self.layerNum-1)*20-3)
    local rect=CCSizeMake(640,G_SH-400)
    touchDialogBg2:setContentSize(rect)
    touchDialogBg2:setOpacity(1)
    touchDialogBg2:setPosition(ccp(0,0))
    touchDialogBg2:setAnchorPoint(ccp(0,0))
    self.bgLayer:addChild(touchDialogBg2,1);

    self.numNode = CCNode:create()
    self.numNode:setPosition(0,0)
    self.bgLayer:addChild(self.numNode)
    self.numList = {}
    self.maskList = {}
    self.jiaList = {}
    self.jianList = {}
    local nums = {10,20,30,40,50,60,70}
    local nums2 = {10,20,30,40,50,60,70}
    self.allNums = nums
    for k,v in pairs(nums2) do
        table.insert(self.allNums,v)
    end
    G_dayin(self.allNums)
    for i=1,#self.allNums,1 do
        -- G_addSp(self.numNode,ccp(320+270*i,640),"ac_sjhx_enterIcon.png",{anchorCcp=ccp(0.5,0.5)})
        -- self.numList[i] = G_addLb(self.numNode,ccp(320+270*i,640),self.allNums[i],25,{anchorCcp=ccp(0.5,0.5),scale=2})
        self.numList[i] = G_addSp(self.numNode,ccp(320+270*i,G_SH-586),"ac_sjhx2_numBg.png",{anchorCcp=ccp(0.5,0.5)})
        if i > 7 then
            G_addSp(self.numList[i],ccp(G_getC(self.numList[i]).x+10,G_getC(self.numList[i]).y),"ac_sjhx2_num"..(i-7)..".png",{anchorCcp=ccp(0.5,0.5)})
        else
            G_addSp(self.numList[i],ccp(G_getC(self.numList[i]).x+10,G_getC(self.numList[i]).y),"ac_sjhx2_num"..i..".png",{anchorCcp=ccp(0.5,0.5)})
        end
        self.jiaList[i] = G_addSp(self.numList[i],ccp(50,G_getC(self.numList[i]).y),"ac_sjhx_jia.png",{anchorCcp=ccp(0.5,0.5)})
        self.jianList[i] = G_addSp(self.numList[i],ccp(50,G_getC(self.numList[i]).y),"ac_sjhx_jian.png",{anchorCcp=ccp(0.5,0.5)})
        self.maskList[i] = G_addSp(self.numList[i],G_getC(self.numList[i]),"ac_sjhx2_numMask.png",{anchorCcp=ccp(0.5,0.5)})
    end
    self.curNumIdx = 4
    if vo.bValue > 0 then
        for k,v in pairs(self.allNums) do
            print(v)
            print(vo.bValue * 100)
            if v == vo.bValue * 100 then
                self.curNumIdx = k
                break
            end
        end
    end
    self:initNums(self.curNumIdx)

    G_addInfoBtn(self.bgLayer,self.layerNum,ccp(600,G_SH-330),4,"ac_sjhx2_info",{anchorCcp=ccp(0.5,0.5)})
    -- local showInfo = function()
    --     if G_checkClickEnable()==false then
    --         do return end
    --     else
    --         base.setWaitTime=G_getCurDeviceMillTime()
    --     end
    --     PlayEffect(audioCfg.mouseClick)
    --     require "luascript/script/game/scene/gamedialog/activityAndNote/acSjhx2InfoDialog"
    --     local sd = acSjhx2InfoDialog:new()
    --     local dialog = sd:init(self.layerNum+1,CCSizeMake(560,800),self)
    --     sceneGame:addChild(dialog,self.layerNum+1)
    -- end

    -- G_addBtn(self.bgLayer,self.layerNum,ccp(600,G_SH-450),"","ac_sjhx2_info.png","ac_sjhx2_info.png",showInfo,{anchorCcp=ccp(0.5,0.5),touchNum=4})
    
    self.jumpEff = false
    local tgdh = function()
        if self.jumpEff == true then
            self.jumpEff = false
        else
            self.jumpEff = true
        end
        self.checked:setVisible(self.jumpEff)
    end
    G_addBtn(self.bgLayer,self.layerNum,ccp(530,160),"","newUI_check_1.png","newUI_check_1.png",tgdh,{anchorCcp=ccp(0.5,0.5)})
    G_addWrapLb(self.bgLayer,ccp(630,160),getlocal("ac_fhjtb_lb_jumpEff"),G_getLS(20,16),80,{anchorCcp=ccp(1,0.5),lbType="right"})
    self.checked = G_addSp(self.bgLayer,ccp(530,160),"newUI_check_2.png",{anchorCcp=ccp(0.5,0.5)})
    self.checked:setVisible(false)

    local numFunc = function()
        local cb = function(fn,data)
            local ret, sData = base:checkServerData(data)
            if ret == true and sData.data.sjhx2 then
                if vo and vo.p1 and vo.p1 < cfg.costnum then
                    playerVoApi:setGems(playerVoApi:getGems() - cfg.netcost * (cfg.costnum - vo.p1))
                end
                acShjx2VoApi:updateData(sData.data.sjhx2)
                vo = acShjx2VoApi:getAcVo()
                if sData.data.sjhx2.idx then
                    -- local idx = sData.data.sjhx2.idx
                    local idx = cfg.optionalReward2[sData.data.sjhx2.bid][sData.data.sjhx2.idx].buffnum
                    print(sData.data.sjhx2.bid)
                    print(sData.data.sjhx2.idx)
                    print(idx)
                    local randNum = 1
                    for k,v in pairs(self.allNums) do
                        if v == idx*100 then
                            randNum = k
                            break
                        end
                    end

                    if self.jumpEff == true then
                        self:initNums(randNum)
                        self.curState = 2
                        self.buffLb:setVisible(true)
                        self.buffLb:setString(getlocal("buff_name_"..vo.buffId,{self.allNums[self.curNumIdx]},{self.allNums[self.curNumIdx]}))
                        self:changeState(2)
                    else
                        self:runNums(self.allNums[randNum])
                    end
                    G_dadian2("ac_sjhx2_lottery",1)
                end
            end
        end
        socketHelper:sjhx2_lottery(self.curBuff,cb)
    end

    local sawang = function()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if vo and vo.p1 and vo.p1 >= cfg.costnum then
            numFunc()
        else
            -- smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),numFunc,getlocal("dialog_title_prompt"),getlocal("ac_sjhx2_costgem",{cfg.netcost}),nil,self.layerNum+1,nil,nil,nilFunc,getlocal("confirm"),getlocal("cancel"))
            require "luascript/script/game/scene/gamedialog/activityAndNote/acSjhx2BuyDialog"
            local sd = acSjhx2BuyDialog:new()
            local dialog = sd:init(self.layerNum+1,CCSizeMake(540,450),self,numFunc)
            sceneGame:addChild(dialog,self.layerNum+1)
        end
    end
    
    local timeStr = activityVoApi:getActivityTimeStr(vo.st, vo.et)
    G_addLb(self.bgLayer,ccp(320,G_SH-356),getlocal("activity_timeLabel"),20,{anchorCcp=ccp(0.5,1)})
    self.timeLb = G_addLb(self.bgLayer,ccp(320,G_SH-376),timeStr,20,{anchorCcp=ccp(0.5,1)})

    local buffStr = ""
    if vo and vo.buffId then
        buffStr = getlocal("buff_name_"..vo.buffId,{self.allNums[self.curNumIdx]},{self.allNums[self.curNumIdx]})
    end
    self.buffLb = G_addWrapLb(self.bgLayer,ccp(320,160),buffStr,G_getLS(20,16),300,{anchorCcp=ccp(0.5,0.5),lbType="center"})
    if (vo.buffTime < base.serverTime or vo.buffTime == 0) and (vo.ab == nil or vo.ab[1] == nil or vo.ab[1] == vo.buffId) then
        self.buffLb:setVisible(false)
    end

    self.itemSp = G_addItem(self.bgLayer,self.layerNum,ccp(260,110),50,FormatItem({sjhx2={p1=1}})[1],{anchorCcp=ccp(0.5,0.5),isNoBg=true})
    self.diamond = G_addSp(self.bgLayer,ccp(260,110),"IconGold.png",{anchorCcp=ccp(0.5,0.5)})

    self.numLb = G_addLb(self.bgLayer,ccp(330,110),"0/"..cfg.costnum,20,{anchorCcp=ccp(0.5,0.5)})

    self.btn1 = G_addBtn(self.bgLayer,self.layerNum,ccp(320,60),getlocal("ac_sjhx2_sw"),"newUI_btn5.png","newUI_btn5.png",sawang,{anchorCcp=ccp(0.5,0.5),touchNum=4})

    local bhFunc = function()
        local cb = function(fn,data)
            local ret, sData = base:checkServerData(data)
            if ret == true and sData.data.sjhx2 then
                acShjx2VoApi:updateData(sData.data.sjhx2)
                local vo = acShjx2VoApi:getAcVo()
                self.timeLb:setString(self:getTimeStr(self.curTime))
                self.timeBar:setPercentage((self.curTime - base.serverTime) / cfg.duration * 100)
                self.barNode:setVisible(true)
                self.timeLb:setVisible(true)
                self.curState = 3
                self:changeState(3)
                G_dadian2("ac_sjhx2_getBuff_"..vo.buffId,1)
            end
        end
        socketHelper:sjhx2_active(cb)
    end

    local buhuo = function()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if vo and vo.buffTime and vo.buffTime > 0 and vo.buffTime > base.serverTime then
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),bhFunc,getlocal("dialog_title_prompt"),getlocal("ac_sjhx2_fgBuff"),nil,self.layerNum+1,nil,nil,nilFunc,getlocal("confirm"),getlocal("cancel"))
        else
            bhFunc()
        end
    end

    self.btn2 = G_addBtn(self.bgLayer,self.layerNum,ccp(180,60),getlocal("ac_sjhx2_phhx"),"newUI_btn6.png","newUI_btn6.png",buhuo,{anchorCcp=ccp(0.5,0.5),touchNum=4})

    self.curTime = 0
    if vo and vo.buffTime and vo.buffTime > 0 then
        self.curTime = vo.buffTime
    end

    self.barNode = CCNode:create()
    self.barNode:setPosition(0,0)
    self.bgLayer:addChild(self.barNode)
    self.timeBar = AddProgramTimer(self.barNode,ccp(320,215),21,22,"","ac_sjhx2_barBg.png","ac_sjhx2_bar.png",20,1,1,255,20,3)

    self.timeLb = G_addLb(self.barNode,ccp(320,215),"",20,{anchorCcp=ccp(0.5,0.5),childNum=6})
    if self.curTime > 0 and self.curTime > base.serverTime then
        self.timeLb:setString(self:getTimeStr(self.curTime))
        self.timeBar:setPercentage((self.curTime - base.serverTime) / cfg.duration * 100)
        self.barNode:setVisible(true)
    else
        self.barNode:setVisible(false)
    end

    print(vo.buffId)
    print(vo.bValue)
    print(vo.buffTime)
    if vo.ab ~= nil and vo.buffTime ~= 0 then
        if vo.ab[1] == vo.buffId and vo.bValue == vo.ab[2] then
            self.curState = 3
        else
            self.curState = 2
        end
    else
        self.curState = 1
    end
    self:changeState(self.curState)
end

function acSjhx2Tab1:getTimeStr(t1)
    local time = t1 - base.serverTime
    local min = math.floor(time/60)
    local sec = time % 60
    if min < 10 then
        min = "0"..min
    end
    if sec < 10 then
        sec = "0"..sec
    end
    return min..":"..sec
end

function acSjhx2Tab1:initNums(idx,half)
    local vo = acShjx2VoApi:getAcVo()
    local cfg = acShjx2VoApi:getCfg()
    self.curNumIdx = idx
    self.numNode:setPositionX(-270*idx)
    if half then
        self.numNode:setPositionX(-270*idx+135)
    end
    for k,v in pairs(self.numList) do
        if k == idx then
            v:setScale(1)
            self.maskList[k]:setVisible(false)
        else
            v:setScale(0.7)
            self.maskList[k]:setVisible(true)
        end
        if cfg.optionalReward2[self.curBuff][1].valueType == 2 then
            self.jianList[k]:setVisible(true)
            self.jiaList[k]:setVisible(false)
        else
            self.jianList[k]:setVisible(false)
            self.jiaList[k]:setVisible(true)
        end
    end
end

function acSjhx2Tab1:runNums(target)
    local nilFunc = function()
        do return end
    end
    self.animLayer = G_addScale9Sp(self.bgLayer,ccp(0,0),"BlackAlphaBg.png",CCRect(1,1,1,1),CCSizeMake(G_SW,G_SH),{anchorCcp=ccp(0,0),opacity=1,callFun=nilFunc,layerNum=self.layerNum+1,touchNum=10})
    local vo = acShjx2VoApi:getAcVo()
    local cfg = acShjx2VoApi:getCfg()
    print(target)
    local onTarTimes = 0
    local curidx = self.curNumIdx
    local curidx2 = self.curNumIdx
    local curTimes = 0.05
    local arr = CCArray:create()
    while onTarTimes < 2 do
        local move = CCMoveTo:create(curTimes/2,ccp(-270*(curidx2+1)+135,0))
        local moveCb = CCCallFunc:create(function ()
            curidx = curidx+1
            print(curidx)
            self:initNums(curidx,true)
        end)
        local move2 = CCMoveTo:create(curTimes/2,ccp(-270*(curidx2+1),0))
        local moveCb2 = CCCallFunc:create(function ()
            if curidx == #self.allNums - 3 then
                curidx = 4
            end
            self:initNums(curidx)
        end)
        curidx2 = curidx2 + 1
        if curidx2 == #self.allNums - 3 then
            curidx2 = 4
        end
        if self.allNums[curidx2] == target then
            onTarTimes = onTarTimes + 1
        end
        arr:addObject(move)
        arr:addObject(moveCb)
        arr:addObject(move2)
        arr:addObject(moveCb2)
        curTimes = curTimes * 1.3
    end
    local afterRun = CCCallFunc:create(function ()
        G_addOneEff(self.bgLayer,ccp(320,G_SH-586),10,"ac_sjhx2_eff",{anchorCcp=ccp(0.5,0.5),isOne=true,isblend=false})
        local vo = acShjx2VoApi:getAcVo()
        local cfg = acShjx2VoApi:getCfg()
        self.curState = 2
        self.buffLb:setVisible(true)
        self.buffLb:setString(getlocal("buff_name_"..vo.buffId,{self.allNums[self.curNumIdx]},{self.allNums[self.curNumIdx]}))
        self:changeState(2)
        self.animLayer:removeFromParentAndCleanup(true)
    end)
    arr:addObject(afterRun)
    local seq = CCSequence:create(arr)
    self.numNode:runAction(seq)
end

function acSjhx2Tab1:changeState(state)
    local vo = acShjx2VoApi:getAcVo()
    local cfg = acShjx2VoApi:getCfg()
    --1:未抽奖
    --2:已抽奖未激活
    --3:已激活
    if state == 1 then
        self.btn2:setVisible(false)
        self.btn1:setPositionX(0)
        self.itemSp:setPositionX(260)
        self.diamond:setPositionX(260)
        self.numLb:setPositionX(330)
        if vo and vo.p1 and vo.p1 > 0 then
            self.numLb:setString(vo.p1.."/"..cfg.costnum)
            if vo.p1 < cfg.costnum then
                self.numLb:setColor(G_ColorRed)
            else
                self.numLb:setColor(G_ColorWhite)
            end
            self.itemSp:setVisible(true)
            self.diamond:setVisible(false)
        else
            self.numLb:setString(FormatNumber(playerVoApi:getGems()).."/"..cfg.netcost * (cfg.costnum - vo.p1))
            if playerVoApi:getGems() < cfg.netcost * (cfg.costnum - vo.p1) then
                self.numLb:setColor(G_ColorRed)
            else
                self.numLb:setColor(G_ColorWhite)
            end
            self.itemSp:setVisible(false)
            self.diamond:setVisible(true)
        end
    elseif state == 2 then
        self.btn2:setVisible(true)
        self.btn1:setPositionX(140)
        self.itemSp:setPositionX(400)
        self.diamond:setPositionX(400)
        self.numLb:setPositionX(470)
        if vo and vo.p1 and vo.p1 > 0 then
            self.numLb:setString(vo.p1.."/"..cfg.costnum)
            if vo.p1 < cfg.costnum then
                self.numLb:setColor(G_ColorRed)
            else
                self.numLb:setColor(G_ColorWhite)
            end
            self.itemSp:setVisible(true)
            self.diamond:setVisible(false)
        else
            self.numLb:setString(FormatNumber(playerVoApi:getGems()).."/"..cfg.netcost * (cfg.costnum - vo.p1))
            if playerVoApi:getGems() < cfg.netcost * (cfg.costnum - vo.p1) then
                self.numLb:setColor(G_ColorRed)
            else
                self.numLb:setColor(G_ColorWhite)
            end
            self.itemSp:setVisible(false)
            self.diamond:setVisible(true)
        end
    else
        self.btn2:setVisible(false)
        self.btn1:setPositionX(0)
        self.itemSp:setPositionX(260)
        self.diamond:setPositionX(260)
        self.numLb:setPositionX(330)
        if vo and vo.p1 and vo.p1 > 0 then
            self.numLb:setString(vo.p1.."/"..cfg.costnum)
            if vo.p1 < cfg.costnum then
                self.numLb:setColor(G_ColorRed)
            else
                self.numLb:setColor(G_ColorWhite)
            end
            self.itemSp:setVisible(true)
            self.diamond:setVisible(false)
        else
            self.numLb:setString(FormatNumber(playerVoApi:getGems()).."/"..cfg.netcost * (cfg.costnum - vo.p1))
            if playerVoApi:getGems() < cfg.netcost * (cfg.costnum - vo.p1) then
                self.numLb:setColor(G_ColorRed)
            else
                self.numLb:setColor(G_ColorWhite)
            end
            self.itemSp:setVisible(false)
            self.diamond:setVisible(true)
        end
    end
end

function acSjhx2Tab1:tick()
    local vo = acShjx2VoApi:getAcVo()
    local cfg = acShjx2VoApi:getCfg()
    if vo and vo.buffTime and vo.buffTime > 0 then
        self.curTime = vo.buffTime
    end
    if self.timeBar ~= nil and self.timeLb ~= nil and self.curTime > 0 then
        print((self.curTime - base.serverTime) / cfg.duration * 100)
        print(self:getTimeStr(self.curTime))
        self.timeBar:setPercentage((self.curTime - base.serverTime) / cfg.duration * 100)
        self.timeLb:setString(self:getTimeStr(self.curTime))
        if self.curTime <= base.serverTime then
            self.barNode:setVisible(false)
            self.timeLb:setVisible(false)
        else
            self.barNode:setVisible(true)
            self.timeLb:setVisible(true)
        end
    end
end

function acSjhx2Tab1:dispose()
    -- base:removeFromNeedRefresh(self.parent)
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end