import SwiftUI

struct YearFilterView: View {
    @EnvironmentObject var audioPlayer: AudioPlayerService

    let years = Array(1965...1995)

    var body: some View {
        HStack {
            Text("From")
                .foregroundColor(.secondary)

            Picker("Start Year", selection: $audioPlayer.yearStart) {
                ForEach(years, id: \.self) { year in
                    Text(String(year)).tag(year)
                }
            }
            .pickerStyle(.menu)
            .tint(.white)

            Text("to")
                .foregroundColor(.secondary)

            Picker("End Year", selection: $audioPlayer.yearEnd) {
                ForEach(years, id: \.self) { year in
                    Text(String(year)).tag(year)
                }
            }
            .pickerStyle(.menu)
            .tint(.white)
        }
        .font(.subheadline)
    }
}
