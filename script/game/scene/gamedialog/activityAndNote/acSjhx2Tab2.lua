acSjhx2Tab2 = commonDialog:new()

function acSjhx2Tab2:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
    
end

function acSjhx2Tab2:init(layerNum,parent)
    self.refreshTime = G_getWeeTs(base.serverTime) + 86400
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self:initTableView()
    return self.bgLayer
end

function acSjhx2Tab2:initTableView()
    G_addSp_noPlist(self.bgLayer,"public/acSjhx/ac_sjhx2_banner.png",ccp(320,G_SH-80),{anchorCcp=ccp(0.5,1),childNum=0})
    G_addWrapLb(self.bgLayer,ccp(320,G_SH-370),getlocal("ac_sjhx2_ldcz"),G_getLS(20,16),400,{anchorCcp=ccp(0.5,0.5),fColor=ccc3(227,139,105),lbType="center"})
    local vo = acShjx2VoApi:getAcVo()
    local cfg = acShjx2VoApi:getCfg()
    
    local callfun = function(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local callfun2 = function(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer,ccp(10,10),self.layerNum,CCSizeMake(620,G_SH-400),callfun,callfun2,150,#cfg.tasklist,{anchorCcp=ccp(0,0)})
end

function acSjhx2Tab2:tvHandler(cell,idx,cellH)
    local vo = acShjx2VoApi:getAcVo()
    local cfg = acShjx2VoApi:getCfg()
    G_addSp(cell,ccp(310,80),"ac_sjhx2_taskBg1.png",{anchorCcp=ccp(0.5,0.5)})
    local task = cfg.tasklist[idx+1]
    local tData = vo.taskList["t"..idx+1]
    local taskName = G_getTaskName(task.tasktype,{FormatNumber(tData[1]-tData[2]*task.value),FormatNumber(task.value)})
    local taskLb = G_addWrapLb(cell,ccp(20,cellH-15),taskName,G_getLS(20,16),400,{anchorCcp=ccp(0,0.5)})
    local reward = task.reward
    G_addItem(cell,self.layerNum,ccp(60,65),80,FormatItem(reward)[1],{anchorCcp=ccp(0.5,0.5),isShowNum=true})

    -- G_addWrapLb(cell,ccp(620,cellH-25),getlocal("ac_hdlz_lb1",{tData[2],task.tasknum}),G_getLS(20,16),150,{anchorCcp=ccp(1,0.5)})

    local lqFunc = function()
        if tData[1]-tData[2]*task.value >= task.value then
            local cb = function(fn,data)
                local ret, sData = base:checkServerData(data)
                if ret == true and sData.data.sjhx2 then
                    acShjx2VoApi:updateData(sData.data.sjhx2)
                    self.tv:reloadData()
                    if sData.data.sjhx2.reward then
                        FormatItem2(sData.data.sjhx2.reward,true,true)
                    end
                    local tab1 = self.parent.acTab1
                    if tab1 and tab1.changeState then
                        tab1:changeState(tab1.curState)
                    end
                    G_dadian2("ac_sjhx2_task"..(idx+1),1)
                end
            end
            socketHelper:sjhx2_task(idx+1,cb)
        end
    end
    local gotoFunc = function()
        G_goToDialog(task.tasktype, self.layerNum, true)
    end
    local lqBtn = G_addBtn(cell,self.layerNum,ccp(520,70),getlocal("daily_scene_get"),"newUI_btn6.png","newUI_btn6.png",lqFunc,{anchorCcp=ccp(0.5,0.5)})
    local qwBtn = G_addBtn(cell,self.layerNum,ccp(520,70),getlocal("activity_heartOfIron_goto"),"newUI_btn5.png","newUI_btn5.png",gotoFunc,{anchorCcp=ccp(0.5,0.5)})
    if tData[2] == task.tasknum then
        lqBtn:setVisible(true)
        lqBtn:setEnabled(false)
        qwBtn:setVisible(false)
    else
        if tData[1]-tData[2]*task.value >= task.value then
            lqBtn:setVisible(true)
            qwBtn:setVisible(false)
        else
            lqBtn:setVisible(false)
            qwBtn:setVisible(true)
        end
    end
end

function acSjhx2Tab2:tick()
    if self.refreshTime and base.serverTime > self.refreshTime then
        self.refreshTime = G_getWeeTs(base.serverTime) + 86400
        self.tv:reloadData()
    end
end