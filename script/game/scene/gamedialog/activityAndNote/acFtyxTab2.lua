acFtyxTab2=commonDialog:new()

function acFtyxTab2:new()
    local nc = {}
    setmetatable(nc, self)
	self.__index=self
    self.layerIndex = 1
    self.taskNodeArr = {}
    self.rebirthData = {}
	return nc
end	

function acFtyxTab2:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent
    self.vo = acFtyxVoApi:getAcVo()
    self:initTableView()
    return self.bgLayer
end

function acFtyxTab2:initTableView()

    self.layer1 = CCLayer:create()
    self.layer1:setContentSize(CCSizeMake(G_SW,G_SH))
    self.bgLayer:addChild(self.layer1)

    self.layer2 = CCLayer:create()
    self.layer2:setContentSize(CCSizeMake(G_SW,G_SH))
    self.bgLayer:addChild(self.layer2)

    self:initLayer1() --飞艇强化
    self:initLayer2() --飞艇重生

    --切换按钮
    local function changgeFunc()
        self.layerIndex =  self.layerIndex == 1 and 2 or 1
        self:updateUI(true)
    end
    local changeBtn = G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW - 90,G_SH - 825), "", "ac_ftyx_btn_change.png", "ac_ftyx_btn_change.png", changgeFunc, {anchorCcp=ccp(0.5,0.5), tag=0, childNum=10})
end

function acFtyxTab2:updateUI(changge)
    -- self.layer1:setVisible(self.layerIndex == 1)
    -- self.layer2:setVisible(self.layerIndex == 2)
    if self.layerIndex == 1 then
        self:updateLayer1()
        self.bgLayer:reorderChild(self.layer1,2)
        self.bgLayer:reorderChild(self.layer2,1)
        self.bkg_qh:setPosition(319.5,G_SH - 513.5)
        self.bkg_hy:setPosition(348,G_SH - 570)
        self.tv:setVisible(false)  
        self.tv:setPositionX(999993)
    else
        self:updateLayer2()
        self.tv:setVisible(true)  
        self.tv:setPositionX(93)
        self.bgLayer:reorderChild(self.layer1,1)
        self.bgLayer:reorderChild(self.layer2,2)
       
        self.bkg_qh:setPosition(349.5,G_SH - 535.5)
        self.bkg_hy:setPosition(317,G_SH - 568)
    end
    local params = {
        ftqh = {
            [1] = {             --初始状态
                [1] = {x = 319.5,y = 513.5},        --位置
                [2] = {sc = 1},                    --大小
                [3] = {op = 255}                  --透明度
            },
            [2] = {            
                [1] = {time = 5,x = 269.5,y = 513.5},        
                [2] = {time = 5,sc = 0.95},                    
                [3] = {time = 5,op = 255* 0.5}                
            },
            [3] = {            
                [1] = {time = 5,x = 349.5,y = 535.5},        
                [2] = {time = 5,sc = 1},                    
                [3] = {time = 5,op = 255}                
            },
        },
        fthy = {
            [1] = {             
                [1] = {x = 348,y = 570},       
                [2] = {sc = 1},                   
                [3] = {op = 255}                 
            },
            [2] = {            
                [1] = {time = 5,x = 398,y = 533},        
                [2] = {time = 5,sc = 1.05},                    
                [3] = {time = 5,op = 255* 0.5}                
            },
            [3] = {            
                [1] = {time = 5,x = 317,y = 538},        
                [2] = {time = 5,sc = 1},                    
                [3] = {time = 5,op = 255}                
            },
        },
        fthy1 = {
            [1] = {             
                [1] = {x =317,y = 538},       
                [2] = {sc = 1},                   
                [3] = {op = 255}                 
            },
            [2] = {            
                [1] = {time = 5,x = 267,y = 508},        
                [2] = {time = 5,sc = 0.95},                    
                [3] = {time = 5,op = 255* 0.5}                
            },
            [3] = {            
                [1] = {time = 5,x = 348,y = 570},        
                [2] = {time = 5,sc = 1},                    
                [3] = {time = 5,op = 255}                
            },
        },
        ftqh1 = {
            [1] = {             
                [1] = {x =349.5,y = 535.5},       
                [2] = {sc = 1},                   
                [3] = {op = 255}                 
            },
            [2] = {            
                [1] = {time = 5,x = 399.5,y = 513.5},        
                [2] = {time = 5,sc = 1.05},                    
                [3] = {time = 5,op = 255* 0.5}                
            },
            [3] = {            
                [1] = {time = 5,x = 319.5,y = 513.5},        
                [2] = {time = 5,sc = 1},                    
                [3] = {time = 5,op = 255}                
            },
        },
    }
    if changge then
        if self.layerIndex == 1 then
            self:showChanggeAni(self.bkg_hy,params.fthy1)
            self:showChanggeAni(self.bkg_qh,params.ftqh1)
        else
            self:showChanggeAni(self.bkg_qh,params.ftqh)
            self:showChanggeAni(self.bkg_hy,params.fthy)
        end
    end
end

function acFtyxTab2:showChanggeAni(node,params)
    local m = 1 / 30
    local data1 = params[1]
    node:setScale(data1[2].sc)
    node:setOpacity(data1[3].op)
    node:setPosition(data1[1].x,G_SH - data1[1].y)

    local data2 = params[2]
    local move1 = CCMoveTo:create(m * data2[1].time,ccp(data2[1].x,G_SH -data2[1].y))
    local scale1 = CCScaleTo:create(m * data2[2].time,data2[2].sc)
    local fade1 = CCFadeTo:create(m * data2[3].time,data2[3].op)
    local carray1=CCArray:create()
    carray1:addObject(move1)
    carray1:addObject(scale1)
    carray1:addObject(fade1)
    local spawn1=CCSpawn:create(carray1)

    local data3 = params[3]
    local move2 = CCMoveTo:create(m * data3[1].time,ccp(data3[1].x,G_SH - data3[1].y))
    local scale2 = CCScaleTo:create(m * data3[2].time,data3[2].sc)
    local fade2 = CCFadeTo:create(m * data3[3].time,data3[3].op)
    local carray2=CCArray:create()
    carray2:addObject(move2)
    carray2:addObject(scale2)
    carray2:addObject(fade2)
    local spawn2=CCSpawn:create(carray2)
    local seq=CCSequence:createWithTwoActions(spawn1,spawn2)
    node:runAction(seq)
end


function acFtyxTab2:initLayer1()
    local x, y = 319.5, G_SH - 513.5
    local bkStr = "public/acFtyx/ac_ftyx_ftqh.png"
    local vo = acFtyxVoApi:getAcVo()
    if vo and vo.appear and vo.appear >= 2 then
        bkStr = "public/acFtyx/ac_ftyxV"..vo.appear.."_ftqh.png"
    end

    local bkg_qh = G_addSp_noPlist(self.layer1, bkStr, ccp(x,y), {anchorCcp=ccp(0.5,0.5)})
    local bW,bH,bX,bY = G_getW(bkg_qh),G_getH(bkg_qh),G_getPx(bkg_qh),G_getPy(bkg_qh)
    local titlabel = G_addWrapLb(bkg_qh,ccp(150,bH - 112),getlocal("ac_ftyx_ftqh_title"),G_getLS(26,22),220,{anchorCcp = ccp(0.5,0.5),lbType = "center"})
    self.bkg_qh = bkg_qh
    local midY = 50
    local midX = -30
    local offsetX = 200
    local offsetY = 460
    local taskList = self.vo.acCfg.taskList
    for key, value in pairs(taskList) do
        local pro = self.vo.task[value.index][1]
        local str = "ac_ftyx_task_bg_" .. value.quality .. ".png"
        local x = (value.index - 1) * midX + offsetX
        local y = bH - (value.index - 1) * midY - offsetY
        local ibg = G_addSp(bkg_qh,ccp(x,y),str)
        local iconStr = "ac_ftyx_task_icon_" .. value.type .. ".png"
        local icon = G_addSp(ibg,ccp(25,30),iconStr,{anchorCcp = ccp(0.5,0.5)})
      
        -- local str = getlocal("ac_ftyx_ftqh_task_" ..value.type,{[1] =value.aid,[2] = pro,[3] = value.value })
        local taskDes = G_addWrapLb(ibg,ccp(55,G_getH(ibg)/2),"",G_getLS(18,16),230,{anchorCcp = ccp(0,0.5),lbType = "left"})
        
        --宝箱
        local function jumpFunc(idx)
            self:clickBox(idx)
        end

        local btn_tjlb,btn_tjlbMenu = G_addBtn(ibg, self.layerNum+1, ccp(G_getW(ibg),G_getH(ibg)/2), "", "ac_jszlg_box.png", "ac_jszlg_box.png", jumpFunc, {tag = value.index,anchorCcp=ccp(0.5, 0.5),childNum = 10})
        btn_tjlb:setDisabledImage(nil)
        btn_tjlb:setSelectedImage(nil)
        --可领特效
        local boxCanEffSp = G_addOneEff(ibg, ccp(G_getW(ibg),G_getH(ibg)/2), 9, "ac_jszlg_canRewardEff_", {delay = 0.1, childNum=2,isblend=false, startIdx=0, tag=100})
        -- 晃一晃
        local time = 0.11
        local rotate1 = CCRotateTo:create(time, 15)
        local rotate2 = CCRotateTo:create(time, -15)
        local rotate3 = CCRotateTo:create(time, 10)
        local rotate4 = CCRotateTo:create(time, -10)
        local rotate5 = CCRotateTo:create(time, 0)
        local delay = CCDelayTime:create(1)
        local acArr = CCArray:create()
        acArr:addObject(rotate1)
        acArr:addObject(rotate2)
        acArr:addObject(rotate3)
        acArr:addObject(rotate4)
        acArr:addObject(rotate5)
        acArr:addObject(delay)
        local seq = CCSequence:create(acArr)
        local repeatForever = CCRepeatForever:create(seq)
        boxCanEffSp:runAction(repeatForever)
        boxCanEffSp:setVisible(false)
        self.taskNodeArr[value.index] = {taskDes = taskDes,btn_tjlb =btn_tjlb,boxCanEffSp = boxCanEffSp,aid = value.aid}
    end
end

function acFtyxTab2:updateLayer1()
    local pzArr = {
        getlocal("armorMatrix_color_1"),
        getlocal("armorMatrix_color_2"),
        getlocal("armorMatrix_color_3"),
        getlocal("armorMatrix_color_4"),
        getlocal("armorMatrix_color_5"),
        getlocal("alienArms_shipColor6"),
    }
    for key, value in pairs(self.taskNodeArr) do
        local state = acFtyxVoApi:getTaskState(key)
        local cfg = self.vo.acCfg.taskList[key]
        -- local shipstr = getlocal("warAirShip_airShip_name_"..value.aid)
        local str = getlocal("ac_ftyx_ftqh_task_" ..cfg.type,{[1] = getlocal("warAirShip_airShip_name_"..value.aid),[2] = pzArr[cfg.value]})
        -- str = shipstr .. str .. pzArr[cfg.value]
        value.taskDes:setString(str)    
        value.boxCanEffSp:setVisible(state == 2)
        if state == 2 then
            value.btn_tjlb:setOpacity(0)
        else
            value.btn_tjlb:setOpacity(255)
        end
        if state == 3 then
            local spNormal = CCSprite:createWithSpriteFrameName("ac_jszlg_boxOpen.png")
            value.btn_tjlb:setNormalImage(spNormal)
        end
    end
end

function acFtyxTab2:clickBox(idx)
    if self.layerIndex ~= 1 then
        return 
    end
    local state = acFtyxVoApi:getTaskState(idx)
    if state == 1 or state == 3 then
        local tab1 = FormatItem(self.vo.acCfg.taskList[idx].r, true,true)
        G_showReward_new(self.layerNum+1, CCSizeMake(600, 600), nil, nil, {}, {tab1}, getlocal("ac_jjhd_award"),nil,nil,true)
    elseif state == 2 then
        local function callback(data)
            if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"})== true then
                FormatItem2(data, true, true)
                local function effEnd()
                    self:updateLayer1()
                end
                G_dadian2("ac_ftyx_task_" .. idx)
                local btn_tjlb = self.taskNodeArr[idx].btn_tjlb
                G_addOneEff(btn_tjlb, getCenterPoint(btn_tjlb), 9, "ac_jszlg_openBoxEff_", {delay = 0.1, childNum=2,isblend=false, startIdx=0, isOne=true, callBack=effEnd})
            end
        end
        acFtyxVoApi:getTaskReward(idx,callback)
    end 
end

function acFtyxTab2:initLayer2()
    self.rebirthData = {}
    self.airShipId = self.vo.aid
    local bkg_hy = G_addSp_noPlist(self.layer2, "public/acFtyx/ac_ftyx_fthy.png", ccp(348,G_SH-533), {anchorCcp=ccp(0.5,0.5)})
    local bW,bH,bX,bY = G_getW(bkg_hy),G_getH(bkg_hy),G_getPx(bkg_hy),G_getPy(bkg_hy)
    self.bkg_hy = bkg_hy
    local mid = bW / 2  +  1
    local titlabel = G_addWrapLb(bkg_hy,ccp(150,bH - 47),getlocal("ac_ftyx_fthy_title"),G_getLS(26,22),220,{anchorCcp = ccp(0.5,0.5),lbType = "center"})
    self.shipName = G_addLb(bkg_hy, ccp(mid,bH - 248),"",30,{anchorCcp=ccp(0.5, 0.5)})
    local title = getlocal("ac_ftyx_fthy_tips1")
    self.tips1=G_addWrapLb(bkg_hy,ccp(mid, bH - 357),title,G_getLS(18,16),300,{anchorCcp=ccp(0.5, 0.5),lbType="left"})
    
    self.tips2 = G_addWrapLb(bkg_hy, ccp(mid,bH - 430),getlocal("ac_ftyx_fthy_tips2"),G_getLS(18,16),300,{anchorCcp=ccp(0.5, 0.5),fColor = ccc3(255,109,98),lbType = "center"})
    self.tips3 = G_addWrapLb(bkg_hy, ccp(mid,bH - 460),getlocal("ac_ftyx_fthy_reward_title"),G_getLS(18,16),300,{anchorCcp=ccp(0.5, 0.5),lbType = "center"})
    --选择飞艇按钮
    local function addFunc()
        if self.layerIndex ~= 2 then
            return 
        end
        --等级不足的处理   airship_lb_upgradeNoAttribute 暂未研究任何飞艇科技并获得属性
        if warAirShipVoApi:checkSysOpen(true) == false then
            do return end
        end
        if acFtyxVoApi:checkFtrebirth() then
            return 
        end

        local function refreshTotoalAddNum(airShipId)
            self.airShipId = airShipId
            local function ftyxLotteryCallBack(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.ftyx then
                    self.rebirthData = FormatItem(sData.data.ftyx.reward)
                    acFtyxVoApi:setRebirthRewardList(self.rebirthData)   --保存到本地
                    self:updateLayer2()
                end
            end
            socketHelper:ftyx_rebirthreward(airShipId,ftyxLotteryCallBack)
        end
        require "luascript/script/game/scene/gamedialog/warAirShip/warAirShipTroopsPanel"
        warAirShipTroopsPanel:initMainPanel(self.parentLayer, self.layerNum, 0, refreshTotoalAddNum, self.notTouch,nil,nil,true)
    end
    
    local selfctBtn, selfctBtnMenu,selfctBtnLabel= G_addBtn(bkg_hy, self.layerNum, ccp(mid,bH - 248), "", "ac_ftyx_btn_add.png", "ac_ftyx_btn_add.png", addFunc, {anchorCcp=ccp(0.5,0.5), tag=0, childNum=2})
    self.selfctBtn = selfctBtn
    selfctBtn:setDisabledImage(nil)
    selfctBtn:setSelectedImage(nil)
    --重生按钮
    local function resetFunc()
        self:resetBtnBack()
    end
    
    local resetShipBtn,menu,resetShipLabel = G_addBtn(bkg_hy, self.layerNum, ccp(mid,bH - 615), "重生", "newUI_btn5.png", "newUI_btn5.png", resetFunc, {anchorCcp=ccp(0.5, 0), childNum=5, touchNum=7})
    self.resetShipBtn = resetShipBtn
    self.resetShipLabel = resetShipLabel
     --材料的tableView
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createHorizontalWithEventHandler(hd,CCSizeMake(430,64),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    self.tv:setPosition(ccp(93,bH - 550))
    bkg_hy:addChild(self.tv)

    self.shipIcon = G_addSp(bkg_hy,ccp(520,bH - 95),"ac_ftyx_ftf.png",{anchorCcp = ccp(0.5,0.5)})


    --已经重铸过
    if self.airShipId then 
        self.rebirthData =acFtyxVoApi:getRebirthRewardList() or {}
        local shipRealIcon = G_showAirShip(self.airShipId,nil,true)
        shipRealIcon:setScale(0.6)
        shipRealIcon:setPosition(ccp(460,bH - 110))
        bkg_hy:addChild(shipRealIcon)
        self.shipRealIcon = shipRealIcon

        local str = "airship_prop_" .. self.airShipId .. ".png"
        local spNormal = CCSprite:createWithSpriteFrameName(str)
        self.selfctBtn:setNormalImage(spNormal)
        self.selfctBtn:setVisible(true)
    end
end

function acFtyxTab2:updateLayer2()
    if acFtyxVoApi:checkFtrebirth() then        --飞艇已经重生
        self.tv:setVisible(true)                --材料列表
        self.resetShipLabel:setString(getlocal("ac_ftyx_fthy_btn2"))  --重铸按钮文字
        self.shipIcon:setVisible(false)
        self.selfctBtn:setVisible(true)
        self.resetShipBtn:setEnabled(false)
    else
        self.tv:setVisible(false)
        self.selfctBtn:setVisible(true)
        self.resetShipLabel:setString(getlocal("ac_ftyx_fthy_btn1"))
        self.shipIcon:setVisible(true)
        self.resetShipBtn:setEnabled(true)
    end
    self.shipName:setVisible(false)
    --选择
    if self.airShipId and acFtyxVoApi:checkFtrebirth() == false then
        local str = "airship_prop_" .. self.airShipId .. ".png"
        local spNormal = CCSprite:createWithSpriteFrameName(str)
        self.selfctBtn:setNormalImage(spNormal)
        self.selfctBtn:setVisible(true)

        self.tv:setVisible(true)
        self.shipIcon:setVisible(false)
        self.resetShipBtn:setEnabled(true)

        if not self.shipRealIcon then
            local shipIcon = G_showAirShip(self.airShipId,nil,true)
            shipIcon:setScale(0.6)
            shipIcon:setPosition(ccp(460,G_getH(self.bkg_hy) - 110))
            self.shipRealIcon = shipIcon
            self.bkg_hy:addChild(shipIcon)
        end
        if self.tv and SizeOfTable(self.rebirthData) > 0 then
            self.tv:setVisible(true)
            self.tv:reloadData()
        end
    end
end


function acFtyxTab2:resetBtnBack()
    if self.layerIndex ~= 2 then
        return 
    end
    if acFtyxVoApi:checkFtrebirth() then
        -- G_showTipsDialog(getlocal("ac_ftyx_fthy_select_tips3"))
        return
    end

    if not self.airShipId then
        G_showTipsDialog(getlocal("ac_ftyx_fthy_select_tips4"))
    else
        local function callback(data)
            if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"})== true then
                FormatItem2(data, true, true)
                self.rebirthData = FormatItem(data)
                self:updateLayer2()
            end
        end

        local function onConfirm()
            acFtyxVoApi:getRebirthData(self.airShipId,callback)
        end

        -- 确认提示
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),getlocal("ac_ftyx_resetConfirm"),nil,self.layerNum+1)
    end
end

function acFtyxTab2:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return #self.rebirthData
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(65,65)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local cellData = self.rebirthData[idx + 1]
    	if cellData then
            local sprite = G_getItemIcon(cellData,60,true,self.layerNum + 1,nil,nil,nil,nil,nil,true)
            sprite:setAnchorPoint(ccp(0,0))
            sprite:setTouchPriority(-(self.layerNum-1)*20-3)
            cell:addChild(sprite)
        end
        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then
    elseif fn=="ccTouchEnded"  then
    elseif fn=="ccScrollEnable" then
       
    end
end

function acFtyxTab2:dispose()
    G_rj("public/acFtyx/ac_ftyx_ftqh.png")
    G_rj("public/acFtyx/ac_ftyx_fthy.png")
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self.taskNodeArr = nil
end

