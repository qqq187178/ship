-- 活动 海钓时光
acHdsgVo = activityVo:new()

function acHdsgVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/hdsgCfg"
    return nc
end

function acHdsgVo:updateSpecialData(data)
    if data then

        if data.cfg then
            self.acCfg = hdsgCfg["cfg"..data.cfg]
            self.version = self.acCfg.version
            self.cfg = data.cfg
        end

        if data.tr then -- 任务领奖标识
            self.taskRwdFlag = data.tr
        else
            self.taskRwdFlag = nil
        end
        
        if data.v then -- 每日海钓时光积分（跨天重置）
            self.score = data.v 
        end

        if data.rank then -- 排行榜领奖标识
            self.rankFlag = data.rank 
        end

        if data.gbFlag then -- 海钓助力（战令）钻石解锁标识
            self.gbFlag = data.gbFlag 
        end

        if data.zgFlag then -- 海钓助力（战令）直购解锁标识
            self.zgFlag = data.zgFlag 
        end

        if data.vr then -- 海钓助力（战令）领奖标识
            self.zgFlagTb = data.vr 
        end

        if data.p1 then -- 挑战普通关卡消耗道具数量
            self.p1 = data.p1 
        end

        if data.p2 then -- 海钓时光积分道具数量
            self.p2 = data.p2 
        end

        if data.p3 then -- 咸鱼币
            self.p3 = data.p3 
        end

        if data.p4 then -- 增幅券
            self.p4 = data.p4 
        end

        if data.p5 then -- 银鱼buff
            self.p5 = data.p5
        end

        if data.p6 then -- 金鱼buff
            self.p6 = data.p6
        end

        if data.gp2 then -- 道具p2已使用的数量
            self.gp2 = data.gp2
        end

        if data.g then -- 渔具数据
            self.gearData = data.g
        end

        if data.l then -- 已抽奖次数
            self.lotteryTimes = data.l
        end

        if data.b then -- 模块道具p1购买的次数
            self.buyTimes = data.b
        else
            self.buyTimes = nil
        end

        if data.bp then -- 关卡内道具购买次数（进背包）
            self.propTimesTb = data.bp
        else
            self.propTimesTb = nil
        end

        if data.mul then -- 当前关卡几倍钓鱼
            self.gameTimes = data.mul
        end

        if data.start then -- 当前关卡数据（钓鱼游戏）
            self.gameData = data.start
        end

        if data.book then -- 图鉴奖励标识
            self.bookFlag = data.book
        end

        if data.u then -- 当前关卡使用道具
            self.gamePropList = data.u
        end

        if data.cr then -- 当前关卡结算奖励
            self.resultRwd = data.cr
        end

        if data.i then -- 结算历史数据，长期保留
            self.historyData = data.i
        end

        if data.ii then -- 结算临时数据，领奖后清空
            self.tempData = data.ii
        end

        if data.p then -- 游戏累积次数
            self.gameStartNum = data.p
        end
    end
end

function acHdsgVo:clearGameData()
    self.gameTimes = nil
    self.tempData = nil
    self.resultRwd = nil
    self.gameData = nil
    self.gamePropList = nil
end


