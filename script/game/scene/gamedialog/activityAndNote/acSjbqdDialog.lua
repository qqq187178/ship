acSjbqdDialog = commonDialog:new()

function acSjbqdDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    G_ap("public/acWorldCup22/acSjbqd")
    G_ap("public/acWorldCup22/board")
    G_ap("public/acZqjl")
    return nc
end

function acSjbqdDialog:initTableView()
    G_addSp_noPlist(self.bgLayer,"public/acWorldCup22/worldCup_bkg.jpg",ccp(0,G_SH),{anchorCcp=ccp(0,1)})
    local cb = function(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.sjbqd then
            acSjbqdVoApi:updateData(sData.data.sjbqd)
            self:initTitle()
        end
    end
    socketHelper:sjbqd_refresh(cb)
end

function acSjbqdDialog:initTitle()
    if self.closeBtn then
        self.closeBtn:setVisible(false)
    end
    if self.closeBtnItem then
        self.closeBtnItem:setEnabled(false)
    end
    
    local function close()
        PlayEffect(audioCfg.mouseClick,self.resetVolume)    
        return self:close()
    end
    local btnClose, btnMenu = G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW-25,G_SH-10), "", "worldCup_close2.png", "worldCup_close2.png", close, {anchorCcp=ccp(1, 1), childNum=1, touchNum=4})
    self.closeBtnItem = btnClose
    self.closeBtn = btnMenu
    local nilFunc = function()
        do return end
    end
    G_addSp(self.bgLayer,ccp(G_SW/2,G_SH-58),"sjbqd_banner.png",{anchorCcp=ccp(0.5,1),callFun=nilFunc,touchNum=6})

    G_addWrapLb(self.bgLayer, ccp(280,G_SH-120), getlocal("sjb_vip_buy_qiandao_desc"), G_getLS(20, 18), 320, {anchorCcp=ccp(0, 1), lbType="left", fColor=ccc3(0,0,0)})

    local vo = acSjbqdVoApi:getAcVo()

    local timeStr = activityVoApi:getActivityTimeStr(vo.st, vo.et)
    -- G_addLb(self.bgLayer,ccp(G_SW/2,G_SH-160),getlocal("activity_timeLabel"),20,{anchorCcp=ccp(0.5,1)})
    G_addLb(self.bgLayer,ccp(G_SW/2,G_SH-60),getlocal("activity_timeLabel"),18,{anchorCcp=ccp(0.5,1),fColor=ccc3(58,96,83)})
    self.timeLb = G_addLb(self.bgLayer,ccp(G_SW/2,G_SH-80),timeStr,18,{anchorCcp=ccp(0.5,1),fColor=ccc3(58,96,83)})

    G_addInfoBtn(self.bgLayer,self.layerNum+1,ccp(G_SW-40,G_SH-90),2,"ac_sjbqd_info",{anchorCcp=ccp(0.5,0.5),touchNum=7})

    G_addScale9Sp(self.bgLayer,ccp(7,0),"sjbqd_bkg.png",CCRect(0,0,0,0),CCSizeMake(626,G_SH-360))
    self.panelLineBg:setVisible(false)
    local callfun = function(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local callfun2 = function(isMoved)
        self.isMoved = isMoved
    end
    local cellNum = math.ceil(SizeOfTable(vo.acCfg.dayList)/4)
    self.tv = G_addTv(self.bgLayer,ccp(10,10),self.layerNum,CCSizeMake(620,G_SH-376),callfun,callfun2,115,cellNum,{anchorCcp=ccp(0,0),touchNum=3})

    local touchDialogBg1 = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),nilFunc);
    touchDialogBg1:setTouchPriority(-(self.layerNum-1)*20-6)
    local rect=CCSizeMake(640,300)
    touchDialogBg1:setContentSize(rect)
    touchDialogBg1:setOpacity(2)
    touchDialogBg1:setPosition(ccp(0,G_SH-50))
    touchDialogBg1:setAnchorPoint(ccp(0,1))
    self.bgLayer:addChild(touchDialogBg1,4);
    local qd = function()
        local cb1 = function(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.sjbqd then
                acSjbqdVoApi:updateData(sData.data.sjbqd)
                self.tv:reloadData()
                self.qdStr:setString(getlocal("addSignBtn"))
                if acSjbqdVoApi:isToday() and vo.qdTimes + vo.bqTimes >= acSjbqdVoApi:curDay() then
                    self.qdBtn:setEnabled(false)
                end
                if sData.data.sjbqd.reward then
                    FormatItem2(sData.data.sjbqd.reward,true,true)
                end
            end 
        end
        socketHelper:sjbqd_sign(cb1)
    end

    local bq = function()
        local cb2 = function(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.sjbqd then
                acSjbqdVoApi:updateData(sData.data.sjbqd)
                self.tv:reloadData()
                local gem = vo.acCfg.repairPrice[math.min(vo.bqTimes,#vo.acCfg.repairPrice)]
                playerVoApi:setGems(playerVoApi:getGems()-gem)
                if acSjbqdVoApi:isToday() and vo.qdTimes + vo.bqTimes >= acSjbqdVoApi:curDay() then
                    self.qdBtn:setEnabled(false)
                end
                if sData.data.sjbqd.reward then
                    FormatItem2(sData.data.sjbqd.reward,true,true)
                end
            end 
        end
        socketHelper:sjbqd_recheck(cb2)
    end

    local btnFunc = function()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if acSjbqdVoApi:isToday() then
            smallDialog:showSureAndCancle("acZqjlBkg.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),bq,getlocal("dialog_title_prompt"),getlocal("ac_sjbqd_bq",{vo.acCfg.repairPrice[math.min(vo.bqTimes+1,#vo.acCfg.repairPrice)]}),nil,self.layerNum+2,nil,nil,nil,getlocal("confirm"),getlocal("cancel"),nil,nil,nil,nil,true)
            -- bq()
        else
            qd()
        end
    end
    local btnStr = getlocal("signBtn")
    if acSjbqdVoApi:isToday() then
        btnStr = getlocal("addSignBtn")
    end
    self.qdBtn,self.qdMenu,self.qdStr = G_addBtn(self.bgLayer,self.layerNum+1,ccp(G_SW-10,G_SH-335),btnStr,"sjbqd_qdbtn.png","sjbqd_qdbtn.png",btnFunc,{anchorCcp=ccp(1,0.5),touchNum=7})
    if acSjbqdVoApi:isToday() and vo.qdTimes + vo.bqTimes >= #vo.acCfg.dayList then
        self.qdBtn:setEnabled(false)
    end
    if acSjbqdVoApi:curDay()==vo.qdTimes + vo.bqTimes then
        self.qdBtn:setEnabled(false)
    end

    local function showBuyDialog()
        require "luascript/script/game/scene/gamedialog/activityAndNote/acQsjcBuySD"
        local td = acQsjcBuySD:new()
        local params = {layerNum = self.layerNum+1, titleStr = getlocal("ac_zbjlds_rewardDisplay"), width = 538, height = 720}
        td:init(params)
    end
    local a,b,lb=G_addBtn(self.bgLayer,self.layerNum+1,ccp(G_SW-92,G_SH-260),getlocal("ac_sjbTq_btn"),"acSjbtq_icon.png","acSjbtq_icon.png",showBuyDialog,{anchorCcp=ccp(0.5,0.5),touchNum=7})
    lb:setPositionY(lb:getPositionY()-13)
end

function acSjbqdDialog:tvHandler(cell,idx,cellH)
    local vo = acSjbqdVoApi:getAcVo()
    local cfg = vo.acCfg
    local cellW = 155
    for i = 1,4,1 do
        local index = idx * 4 + i
        local qdCfg = cfg.dayList[index]
        if qdCfg == nil then
            do return end
        end
        if qdCfg.bgPic then
            G_addSp(cell,ccp(cellW*(i-0.5),cellH/2),qdCfg.bgPic,{anchorCcp=ccp(0.5,0.5)})
        end
        if qdCfg.pic then
            G_addSp(cell,ccp(cellW*(i-0.5)+40,cellH/2-5),qdCfg.pic,{anchorCcp=ccp(0.5,0.5)})
        end
        local item = FormatItem(qdCfg.r)[1]
        G_addItem(cell,self.layerNum,ccp(cellW*(i-0.5)-20,cellH/2),60,item,{anchorCcp=ccp(0.5,0.5),isShowNum=true})
        local dayStr = ""..index
        if index < 10 then
            dayStr = "0"..index
        end
        local dayLb = G_addLb(cell,ccp(cellW*(i-0.5)+40,cellH/2+30),dayStr,30,{anchorCcp=ccp(0.5,0.5),boldFlag=true})
        if acSjbqdVoApi:isToday() == true and vo.last ~= 0 then
            if vo.qdTimes + vo.bqTimes >= index then
                G_addSp(cell,ccp(cellW*(i-0.5),cellH/2),"sjbqd_got.png",{anchorCcp=ccp(0.5,0.5)})
            elseif vo.qdTimes + vo.bqTimes < index and acSjbqdVoApi:curDay() >= index then
                G_addSp(cell,ccp(cellW*(i-0.5),cellH/2),"sjbqd_buqian.png",{anchorCcp=ccp(0.5,0.5)})
            end
        else
            if vo.qdTimes + vo.bqTimes + 1 > index then
                G_addSp(cell,ccp(cellW*(i-0.5),cellH/2),"sjbqd_got.png",{anchorCcp=ccp(0.5,0.5)})
            elseif vo.qdTimes + vo.bqTimes + 1 == index then
                dayLb:setColor(ccc3(255,239,130))
                G_addSp(cell,ccp(cellW*(i-0.5),cellH/2),"sjbqd_canget.png",{anchorCcp=ccp(0.5,0.5)})
            elseif vo.qdTimes + vo.bqTimes + 1 < index and acSjbqdVoApi:curDay() >= index then
                G_addSp(cell,ccp(cellW*(i-0.5),cellH/2),"sjbqd_buqian.png",{anchorCcp=ccp(0.5,0.5)})
            end
        end
        
        -- if index <= vo.qdTimes then
        --     G_addScale9Sp(cell,ccp(cellW*(i-0.5),cellH/2),"BlackAlphaBg.png",CCRect(0,0,0,0),CCSizeMake(cellW-5,cellH),{anchorCcp=ccp(0.5,0.5)})
        -- end
    end
end

function acSjbqdDialog:dispose()
    G_rp("public/acWorldCup22/acSjbqd")
    G_rp("public/acWorldCup22/board")

    G_rp("public/acZqjl")
end