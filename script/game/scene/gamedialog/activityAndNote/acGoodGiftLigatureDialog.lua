acGoodGiftLigatureDialog=commonDialog:new()

function acGoodGiftLigatureDialog:new()
	local nc={}
    setmetatable(nc, self)
	self.__index=self
    G_ap("public/acGoodGiftLigature/acGoodGiftLigature")
    G_ap("boatImage/newUI2/newUI_iconFlicker")
    G_ap("public/acPjlx/acPjlx3")
    self.lineNodeArr = {}
    self.taskNodeArr = {}
    self.rewardNodeArr = {}
	return nc
end	

function acGoodGiftLigatureDialog:initBg()

    local xxBkg =CCSprite:create("public/acGoodGiftLigature/ac_hllx_bg.jpg")
    xxBkg:setAnchorPoint(ccp(0.5,1))
    xxBkg:setScaleX(640/xxBkg:getContentSize().width)
    xxBkg:setScaleY((G_VisibleSizeHeight-85)/xxBkg:getContentSize().height)
    xxBkg:setPosition(ccp(G_VisibleSizeWidth*0.5, G_VisibleSizeHeight-85))
    self.bgLayer:addChild(xxBkg)

    self.rewardLayer=CCLayer:create()
    self.rewardLayer:setContentSize(CCSizeMake(G_SW,G_SH))
    self.rewardLayer:setPosition(0,0)
    self.bgLayer:addChild(self.rewardLayer)

    self.batchNode = CCSpriteBatchNode:create("public/acGoodGiftLigature/acGoodGiftLigature.pvr.ccz")
    self.batchNode:setContentSize(CCSizeMake(G_SW,G_SH))
    self.batchNode:setPosition(0,0)
    self.bgLayer:addChild(self.batchNode)

    local tips =  CCSprite:createWithSpriteFrameName("ac_hllx_tips_f.png")  
    tips:setPosition(ccp(G_SW / 2,G_SH - 170))
    self.batchNode:addChild(tips)
    tips:setBatchNode(self.batchNode)
    
    local timeTips=GetTTFLabel(getlocal("activity_timeLabel") .. " :",G_getLS(20,18))
    timeTips:setColor(ccc3(101,227,254))
    timeTips:setAnchorPoint(ccp(0.5,0.5))
    timeTips:setPosition(ccp(G_SW / 2,G_SH - 96))
    self.bgLayer:addChild(timeTips)

    local vo= acGoodGiftLigatureVoApi:getAcVo()
    local timeStr=activityVoApi:getActivityTimeStr(vo.st,vo.et)
    local messageLabel=GetTTFLabel(timeStr,G_getLS(20,18))
    messageLabel:setAnchorPoint(ccp(0.5,0.5))
    messageLabel:setPosition(ccp(G_VisibleSizeWidth/2, G_SH-115))
    self.bgLayer:addChild(messageLabel)

    local ac_hllx_tips_des=GetTTFLabel(getlocal("ac_hllx_tips_des"),G_getLS(20,18))
    ac_hllx_tips_des:setAnchorPoint(ccp(0.5,0.5))
    ac_hllx_tips_des:setPosition(ccp(G_SW / 2,G_SH - 165))
    self.bgLayer:addChild(ac_hllx_tips_des)

    local bigFloor = CCSprite:createWithSpriteFrameName("ac_hllx_big_floor.png")  
    bigFloor:setAnchorPoint(ccp(0,0))
    bigFloor:setPosition(0,0)
    self.batchNode:addChild(bigFloor)
    bigFloor:setBatchNode(self.batchNode)

    local messageLabel1=GetTTFLabel(getlocal("ac_hllx_bigReward_des"),G_getLS(20,18))
    messageLabel1:setAnchorPoint(ccp(0,0.5))
    messageLabel1:setPosition(ccp(5, 127))
    self.bgLayer:addChild(messageLabel1)

    local tb = {paramTb = {}, anchorCcp = ccp(1, 0.5)}
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW, G_SH-105), 4, "ac_hllx_info_des",tb)

end

function acGoodGiftLigatureDialog:loadingData()
    local function hllxRefreshCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.hllx then
            acGoodGiftLigatureVoApi:updateData(sData.data.hllx)
            self:initTask()
            self:initBigReward()
            self:refreshTask()
            self:refreshLine()
            self:refreshReward()
            self:refreshBigreward()
        end
    end
    socketHelper:hllx_refresh(hllxRefreshCallBack)
end

function acGoodGiftLigatureDialog:initTask()
    local num = 1                   --计算任务格子数量
    local row = 5                   --行
    local col = 5                   --列
    local line_num = 1              --计算线的数量
    local spacing_x = 23            --行间距
    local spacing_y = 26            --列间距
    local x_offset = 76.5           --第一个格子 x偏移量
    local y_offest = 272            --第一个格子 y偏移量
    local spriteWidth = 101         --格子宽
    local spriteHeight = 90         --格子高
    local vo= acGoodGiftLigatureVoApi:getAcVo()
    local function goBtnCallback(idx,y,z)
        self:clickReward(idx)
    end

    for i = 1, row do 
        for j = 1, col do 
            local index = num
            if j == col then        --右排大奖
                index = i + 100
            end
            if i == row then        --底部大奖
                spacing_y = 30
                index = row + j + 100  - 1
            end
            local goMenu,node
            if i == row and j == col then   --排除最后一个
            else
                node = CCNode:create()
                local taskImage,titlestr = self:getTastImage(index)
                local goBtn,btn_label=GetButtonItem(taskImage,taskImage,taskImage,goBtnCallback,index,titlestr,16,78)
                if btn_label then
                    btn_label:setPositionY(20)
                end
                goBtn:setAnchorPoint(ccp(0.5,0.5))
                goBtn:setDisabledImage(nil)
                goBtn:setSelectedImage(nil)
                goMenu=CCMenu:createWithItem(goBtn)
                goMenu:setAnchorPoint(ccp(0.5,0.5))
                goMenu:setTouchPriority(-(self.layerNum-1)*20-4)
                node:setContentSize(goMenu:getContentSize())
                goMenu:setPosition(0,0)
                local x = (j-1)*(spriteWidth + spacing_x) + x_offset
                local y = G_SH - ((i-1)* (spriteHeight + spacing_y)) - y_offest
                node:addChild(goMenu)
                node:setPosition(x,y)

                local no_sp,ok_sp,icon_no,icon_ok,sp_get,effectsp,effectrow,effectcol
                if index < 100 then
                    local type = vo.acCfg.taskList[index].type
                    if type == "up1" or type == "up2" then
                        type = "up"
                    end
                    no_sp =  CCSprite:createWithSpriteFrameName("ac_hllx_task_nf.png")  --未完成框
                    ok_sp =  CCSprite:createWithSpriteFrameName("ac_hllx_task_okf.png") --已完成框
                    icon_no = CCSprite:createWithSpriteFrameName("ac_hllx_task_".. type .. "_1.png")  
                    icon_ok = CCSprite:createWithSpriteFrameName("ac_hllx_task_".. type .. "_2.png") 
                    effectsp = G_addOneEff(self.rewardLayer, ccp(x,y), 10, "ac_hllx_task_effect", {delay = 0.08, childNum=3, scale=1,blendInfo={GL_SRC_ALPHA,GL_ONE}})
       
                    icon_no:setPosition(x,y)
                    icon_ok:setPosition(x,y)
                    self.batchNode:addChild(icon_no)
                    self.batchNode:addChild(icon_ok)
                    -- node:addChild(icon_no)
                    -- node:addChild(icon_ok)
                    icon_no:setBatchNode(self.batchNode)
                    icon_ok:setBatchNode(self.batchNode)

                else
                    no_sp =  CCSprite:createWithSpriteFrameName("ac_hllx_reward_nof.png")  --未完成框
                    ok_sp =  CCSprite:createWithSpriteFrameName("ac_hllx_reward_okf.png")  --已完成框
                    sp_get = CCSprite:createWithSpriteFrameName("ac_hllx_reward_get.png")  
                    effectsp = G_addOneEff(self.rewardLayer,ccp(x,y), 10, "ac_hllx_reward_effect", {delay = 0.08, childNum=3, scale=1,blendInfo={GL_SRC_ALPHA,GL_ONE}})
                    -- node:addChild(sp_get,2)
                    self.batchNode:addChild(sp_get)
                    sp_get:setVisible(false)
                    sp_get:setPosition(x,y)
                    sp_get:setBatchNode(self.batchNode)
                end
                -- node:addChild(no_sp)
                -- node:addChild(ok_sp)
                no_sp:setPosition(x,y)
                ok_sp:setPosition(x,y)
                effectsp:setVisible(false)
                self.batchNode:addChild(no_sp)
                self.batchNode:addChild(ok_sp)
                no_sp:setBatchNode(self.batchNode)
                ok_sp:setBatchNode(self.batchNode)
                -- effectsp:setBatchNode(self.batchNode)
                self.rewardLayer:addChild(node,2)

                if j < col then         --创建线
                    if i ~= row then
                        self.taskNodeArr[num] = {goBtn = goBtn,icon_ok = icon_ok,btn_label = btn_label,ok_sp = ok_sp,effectsp = effectsp}
                        num = num + 1
                        if not self.lineNodeArr[i] then
                            self.lineNodeArr[i] = {}
                        end
                        local sp_line_f_x = x + spriteWidth / 2 - 20    --横线x
                        local sp_line_f_y = y                           --横线y 
                        local sp_line1_f_x = x                          --竖线x
                        local sp_line1_f_y = y - spriteHeight / 2 + 15      --竖线y
                        local sp_line_f = LuaCCScale9Sprite:createWithSpriteFrameName("ac_hllx_row_f.png", CCRect(0, 0, 5, 5),function()end)  --横线底图 
                        sp_line_f:setVisible(false)
                        sp_line_f:setContentSize(CCSizeMake(50,15))
                        sp_line_f:setAnchorPoint(ccp(0,0.5))
                        sp_line_f:setPosition(sp_line_f_x,sp_line_f_y)
                        self.rewardLayer:addChild(sp_line_f,1)

                        effectrow = G_addOneEff(self.rewardLayer,ccp(sp_line_f_x + 50,sp_line_f_y), 10, "ac_hllx_line_effect", {delay = 0.08, childNum=3, scale=1,blendInfo={GL_SRC_ALPHA,GL_ONE}})
                        local sp_line = LuaCCScale9Sprite:createWithSpriteFrameName("ac_hllx_row_p.png", CCRect(0, 0, 5, 5),function()end)
                        sp_line:setVisible(false)
                        sp_line:setContentSize(CCSizeMake(50,15))
                        sp_line:setAnchorPoint(ccp(0,0.5))
                        sp_line:setPosition(sp_line_f_x,sp_line_f_y)
                        self.rewardLayer:addChild(sp_line,1)
                        effectrow:setAnchorPoint(ccp(0.5,1))
                        effectrow:setRotation(90)
                        self.lineNodeArr[i][line_num] = {sp_line_f = sp_line_f,sp_line = sp_line,effectLine = effectrow}
                        line_num = line_num + 1
                        effectrow:setVisible(false)

                        local sp_line1_f = LuaCCScale9Sprite:createWithSpriteFrameName("ac_hllx_col_f.png", CCRect(0, 0, 5, 5),function()end)  --竖线底图
                        sp_line1_f:setVisible(false)
                        sp_line1_f:setContentSize(CCSizeMake(15,50))
                        sp_line1_f:setAnchorPoint(ccp(0.5,1))
                        sp_line1_f:setPosition(sp_line1_f_x,sp_line1_f_y)
                        self.rewardLayer:addChild(sp_line1_f,1)

                        effectcol = G_addOneEff(self.rewardLayer, ccp(sp_line1_f_x,sp_line1_f_y - 10), 10, "ac_hllx_line_effect", {delay = 0.08, childNum=3, scale=1,blendInfo={GL_SRC_ALPHA,GL_ONE}})
                        local sp_line1 = LuaCCScale9Sprite:createWithSpriteFrameName("ac_hllx_col_p.png", CCRect(0, 0, 5, 5),function()end)  --竖线
                        sp_line:setVisible(false)
                        sp_line1:setContentSize(CCSizeMake(15,50))
                        sp_line1:setAnchorPoint(ccp(0.5,1))
                        sp_line1:setPosition(sp_line1_f_x,sp_line1_f_y)
                        self.rewardLayer:addChild(sp_line1,1)
                        effectcol:setAnchorPoint(ccp(0.5,1))
                        self.lineNodeArr[i][line_num] = {sp_line_f = sp_line1_f,sp_line = sp_line1,effectLine = effectcol}
                        line_num = line_num + 1
                        effectcol:setVisible(false)
                    end   
                end 
                if index > 100 then
                    local redata = FormatItem(vo.acCfg.rewardList[index - 100].r)[1]
                    local sprite = G_getItemIcon(redata, 100,true,self.layerNum + 1,nil,nil,nil,nil,nil,true,nil,30,nil,nil,1)
                    sprite:setTouchPriority(-(self.layerNum-1)*20-3)
                    sprite:setScale(0.7)
                    sprite:setAnchorPoint(ccp(0.5,0.5))
                    sprite:setPosition(0,4)
                    node:addChild(sprite,1)
                    self.rewardNodeArr[index - 100] = {goBtn = goBtn,sp_get = sp_get,btn_label = btn_label,ok_sp = ok_sp,effectsp = effectsp}
                end
            end
           
        end 
        line_num = 1
    end
end

function acGoodGiftLigatureDialog:initBigReward()
    local width = 90
    local minOffset = 7
    local offsetX = 90
    local vo= acGoodGiftLigatureVoApi:getAcVo()
    local rewarTb = FormatItem(vo.acCfg.bigReward,nil,true)
    for k,v in pairs(rewarTb) do
        local sprite = G_getItemIcon(v, 90,true,self.layerNum + 1,nil,nil,nil,nil,nil,true)
	    sprite:setAnchorPoint(ccp(0.5,0.5))
        sprite:setPosition((k -1) * (width + minOffset) + offsetX ,55)
        -- sprite:setScale(0.9)
        if v.isflash then
            local flickerPic = G_flickerTb[v.isflash]
            G_addOneEff(self.bgLayer, ccp((k -1) * (width + minOffset) + offsetX ,55), 15, flickerPic, {delay = 0.08, childNum=5, scale=0.95, blendInfo={GL_SRC_ALPHA,GL_ONE}})
        end
        sprite:setTouchPriority(-(self.layerNum-1)*20-3)
	    self.bgLayer:addChild(sprite)
    end

    local function goBtnCallback1(x,y)
        local state = acGoodGiftLigatureVoApi:checkBigRewardState()
        if state == 1 then      --未完成
            G_showTipsDialog(getlocal("ac_hllx_bigReward_btn_des"))
        elseif state == 2 then --完成未领奖
            self:getReward(3)
        elseif state == 3 then -- 已领奖

        end
    end

    self.getLabel=GetTTFLabel(getlocal("activity_wanshengjiedazuozhan_complete"),G_getLS(28,26))
    self.getLabel:setAnchorPoint(ccp(0.5,0.5))
    self.getLabel:setPosition(ccp(G_VisibleSizeWidth - 95,55))
    self.bgLayer:addChild(self.getLabel)
    self.getLabel:setVisible(false)

    local bigRewardBtn=GetButtonItem("newUI_btn5.png","newUI_btn5.png","newUI_btn5.png",goBtnCallback1,66,"领取",22,77)
    bigRewardBtn:setAnchorPoint(ccp(0.5,0.5))
    bigRewardBtn:setDisabledImage(nil)
    bigRewardBtn:setSelectedImage(nil)
    local bigRewardMenu=CCMenu:createWithItem(bigRewardBtn)
    bigRewardMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    bigRewardMenu:setPosition(ccp(G_VisibleSizeWidth - 95,55))
    self.bgLayer:addChild(bigRewardMenu)
    self.bigRewardBtn = bigRewardBtn
end

function acGoodGiftLigatureDialog:refreshTask()
    if self:checkCanRefresh() == false then
        do return end
    end
    local vo= acGoodGiftLigatureVoApi:getAcVo()
    for i=1,#self.taskNodeArr do  --刷新任务状态
        local taskImage
        local node = self.taskNodeArr[i] 
        local state = acGoodGiftLigatureVoApi:checkTaskState(i)
        if state == 1 then
            taskImage = "ac_hllx_task_no.png"
            node.icon_ok:setVisible(false)
            node.ok_sp:setVisible(false)
            node.effectsp:setVisible(false)
        elseif state == 2 then 
            node.icon_ok:setVisible(true)
            node.ok_sp:setVisible(true)
            node.effectsp:setVisible(true)
            taskImage = "ac_hllx_task_ok.png"
        elseif state == 3 then
            node.icon_ok:setVisible(true)
            node.ok_sp:setVisible(true)
            taskImage = "ac_hllx_task_ok.png"
            node.effectsp:setVisible(false)
        end

        local spNormal = CCSprite:createWithSpriteFrameName(taskImage)
        node.goBtn:setNormalImage(spNormal)

        local max = vo.acCfg.taskList[i].value
        local cur = vo.task[i][1]
        if cur > max then
            cur = max
        end
        if cur >= 1000 then
            cur =  math.floor(cur / 1000 ).. "k"
        end
        if max >= 1000 then
            max =  math.floor(max / 1000) .. "k"
        end
        -- local cur1 = FormatNumber(cur)
        -- local max1 = FormatNumber(max)
        node.btn_label:setString(cur .. "/" .. max)
    end
end

function acGoodGiftLigatureDialog:refreshReward()
    if self:checkCanRefresh() == false then
        do return end
    end
    for i=1,#self.rewardNodeArr do  --刷新奖励状态
        local node = self.rewardNodeArr[i]
        local state = acGoodGiftLigatureVoApi:checkRewardState(i)
        if state == 1 then
            node.goBtn:setEnabled(false)
            node.sp_get:setVisible(false)
            node.ok_sp:setVisible(false)
            node.effectsp:setVisible(false)
        elseif state == 2 then 
            node.goBtn:setEnabled(true)
            node.sp_get:setVisible(false)
            node.ok_sp:setVisible(true)
            node.effectsp:setVisible(true)
        elseif state == 3 then
            node.goBtn:setEnabled(false)
            node.sp_get:setVisible(true)
            node.ok_sp:setVisible(false)
            node.effectsp:setVisible(false)
        end
    end
end

function acGoodGiftLigatureDialog:refreshLine()
    if self:checkCanRefresh() == false then
        do return end
    end
    local row = 4
    local num = 8
    for i=1,row do  
        for j=1,num do  
            local node = self.lineNodeArr[i][j]
            node.sp_line:setVisible(false)
            local state = acGoodGiftLigatureVoApi:checkLineState(i,j)
            if state then
                -- node.sp_line:setVisible(true)
                node.sp_line_f:setVisible(false)
                node.effectLine:setVisible(true)
            else
                node.sp_line_f:setVisible(true)
                -- node.sp_line:setVisible(false)
                node.effectLine:setVisible(false)
            end
        end
    end
end

function acGoodGiftLigatureDialog:getTastImage(idx)
    local vo= acGoodGiftLigatureVoApi:getAcVo()
    local image,title
    if idx < 100 then
        local max = vo.acCfg.taskList[idx].value
        local cur = vo.task[idx][1]
        title = cur .. "/" .. max
        image =  "ac_hllx_task_no.png"
    else
        image =  "ac_hllx_reward_f.png"
        title = nil
    end
    return image,title
end

function acGoodGiftLigatureDialog:refreshBigreward()
    if self:checkCanRefresh() == false then
        do return end
    end
    local state = acGoodGiftLigatureVoApi:checkBigRewardState()
    local btn_label=tolua.cast(self.bigRewardBtn:getChildByTag(77),"CCLabelTTF")
    if btn_label then
        if state == 1 then  
            self.getLabel:setVisible(false)
            self.bigRewardBtn:setVisible(true)
            local spNormal = CCSprite:createWithSpriteFrameName("newUI_btn5.png")
            self.bigRewardBtn:setNormalImage(spNormal)
            btn_label:setString(getlocal("local_war_incomplete"))
        elseif state == 2 then 
            self.getLabel:setVisible(false)
            self.bigRewardBtn:setVisible(true)
             local spNormal = CCSprite:createWithSpriteFrameName("newUI_btn6.png")
             self.bigRewardBtn:setNormalImage(spNormal)
            btn_label:setString(getlocal("superEquipLimit_tab1_drawBtn"))
        elseif state == 3 then 
            self.getLabel:setVisible(true)
            self.bigRewardBtn:setVisible(false)
            btn_label:setString(getlocal("activity_wanshengjiedazuozhan_complete"))
        end
    end
end

function acGoodGiftLigatureDialog:clickReward(idx)
    local clientCfg,titleStr
    local vo= acGoodGiftLigatureVoApi:getAcVo()
    if idx > 100 then      --奖励格子 
        local state = acGoodGiftLigatureVoApi:checkRewardState(idx - 100)
        if state == 2 then  
            self:getReward(2,idx - 100)
            return
        end
        clientCfg = vo.acCfg.rewardList[idx - 100]
        titleStr = getlocal("ac_hllx_reward_title")
    else                   --任务格子
        local state = acGoodGiftLigatureVoApi:checkTaskState(idx)
        if state == 2 then
            self:getReward(1,idx)
            return
        end
        clientCfg = vo.acCfg.taskList[idx]
        titleStr = self:getTaskTitle(clientCfg.type)
    end
    local vo= acGoodGiftLigatureVoApi:getAcVo()
    local data = {
        dataTb = clientCfg,
        layerNum = self.layerNum + 1,
        titleStr = titleStr,
    }
    acGoodGiftLigatureVoApi:showRewardDialog(data)
end

function acGoodGiftLigatureDialog:getTaskTitle(type)
    local title_key = type
    if type == "up1" or type == "up2" then
        title_key = "up"
    end
    return getlocal("ac_hllx_task_" .. title_key)
end

function acGoodGiftLigatureDialog:getReward(type,idx)
     --领奖
    local function hllxRewardCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.hllx then
            acGoodGiftLigatureVoApi:updateData(sData.data.hllx)
            if sData.data.hllx.reward then
                FormatItem2(sData.data.hllx.reward, true, true)
            end
            if type == 1 then
                self:refreshTask()
                self:refreshLine()
                self:refreshReward()
                self:refreshBigreward()
                G_dadian2("ac_hllx_task_"..idx, 1)
            elseif type == 2 then
                self:refreshReward()
                self:refreshLine()
                G_dadian2("ac_hllx_reward_"..idx, 1)
            elseif type == 3 then
                self:refreshBigreward()
                G_dadian2("ac_hllx_big_reward", 1)
            end
        end
    end
    local params = {
        type = type,  -- //领奖类型  1:任务领奖  2:rewardList领奖 3:领大奖
        idx = idx, -- //领奖需要的索引 ，任务领奖和rewardList需要，大奖不需要
    }
    socketHelper:hllx_reward(params,hllxRewardCallBack)
end

function acGoodGiftLigatureDialog:dispose()
    G_rj("public/acGoodGiftLigature/ac_hllx_bg.jpg")
    G_rp("public/acGoodGiftLigature/acGoodGiftLigature")
    G_rp("boatImage/newUI2/newUI_iconFlicker")
    G_rp("public/acPjlx/acPjlx3")
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self.lineNodeArr = nil
    self.taskNodeArr = nil
    self.rewardNodeArr = nil
end
